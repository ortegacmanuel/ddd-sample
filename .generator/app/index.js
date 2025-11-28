/*
 * DDD Slice Generator for Laravel/PHP
 * Generates STATE_CHANGE and STATE_VIEW slices
 */

var Generator = require('yeoman-generator');
var slugify = require('slugify');

let config = {};

module.exports = class extends Generator {

    constructor(args, opts) {
        super(args, opts);
        this.givenAnswers = opts.answers;
        
        // Load config.json from workspace root (same as sample generators)
        try {
            config = require(this.env.cwd + "/config.json");
            this.log('Config loaded successfully:', config.slices ? config.slices.length : 0, 'slices found');
        } catch (error) {
            this.log('ERROR loading config.json:', error.message);
            throw error;
        }
        
        // Initialize codeGen config
        this.codeGen = config.codeGen || {};
    }

    async prompting() {
        // First, check if codeGen configuration exists, if not prompt for it
        const codeGenPrompts = [];
        
        if (!this.codeGen.application) {
            codeGenPrompts.push({
                type: 'input',
                name: 'application',
                message: 'HTTP Layer path (e.g., Apps/Api):',
                default: 'app/Http/Actions'
            });
        }
        
        if (!this.codeGen.rootPackage) {
            codeGenPrompts.push({
                type: 'input',
                name: 'rootPackage',
                message: 'Root Package namespace (e.g., CoverManager):',
                default: 'App'
            });
        }
        
        if (!this.codeGen.contextPackage) {
            codeGenPrompts.push({
                type: 'input',
                name: 'contextPackage',
                message: 'Context Package for bounded contexts (e.g., Core):',
                default: 'Core'
            });
        }
        
        if (codeGenPrompts.length > 0) {
            const codeGenAnswers = await this.prompt(codeGenPrompts);
            // Merge answers into codeGen config
            this.codeGen = { ...this.codeGen, ...codeGenAnswers };
        }
        
        // Match sample generator pattern
        this.answers = await this.prompt([
            {
                type: 'list',
                name: 'sliceType',
                message: 'Which type of slice do you want to generate?',
                choices: [
                    { name: 'STATE_CHANGE (Commands/Entities)', value: 'STATE_CHANGE' },
                    { name: 'STATE_VIEW (Queries/ReadModels)', value: 'STATE_VIEW' }
                ]
            },
            {
                type: 'list',
                name: 'slice',
                message: 'Which slice should be generated?',
                choices: (answers) => {
                    // Filter slices by type and map to choices (like sample generator does)
                    const filteredSlices = config.slices.filter((slice) => slice.sliceType === answers.sliceType);
                    return filteredSlices.map((slice) => ({
                        name: `${sliceTitle(slice.title)} (${slice.context})`,
                        value: slice.title
                    }));
                }
            },
            {
                type: 'checkbox',
                name: 'commands',
                message: 'Which commands should be generated?',
                when: (answers) => answers.sliceType === 'STATE_CHANGE',
                choices: (answers) => {
                    // Find slice and get commands (like sample generator does)
                    const slice = config.slices.find((s) => s.title === answers.slice);
                    if (!slice || !slice.commands) {
                        return [];
                    }
                    return slice.commands.filter(cmd => cmd.title).map(cmd => cmd.title);
                }
            },
            {
                type: 'checkbox',
                name: 'readmodels',
                message: 'Which read models should be generated?',
                when: (answers) => answers.sliceType === 'STATE_VIEW',
                choices: (answers) => {
                    // Find slice and get readmodels (like sample generator does)
                    const slice = config.slices.find((s) => s.title === answers.slice);
                    if (!slice || !slice.readmodels) {
                        return [];
                    }
                    return slice.readmodels.filter(rm => rm.title).map(rm => rm.title);
                }
            }
        ]);
    }

    // Use writeSlice() like sample generator (Yeoman auto-calls non-underscore methods)
    writeSlice() {
        const sliceTitle = this.answers.slice;
        
        if (!sliceTitle) {
            this.log('No slice selected');
            return;
        }
        
        this.log('');
        this.log('Generating slice:', sliceTitle);
        this.log('');
        
        // Pass slice TITLE (string) like sample generator does
        if (this.answers.sliceType === 'STATE_CHANGE') {
            this._writeSingleStateChangeSlice(sliceTitle);
        } else {
            this._writeSingleStateViewSlice(sliceTitle);
        }
        
        this.log('');
        this.log('✓ Generation complete!');
    }

    _writeSingleStateChangeSlice(sliceTitle) {
        // Find slice by title (like sample generator does)
        const slice = this._findSlice(sliceTitle);
        
        if (!slice) {
            this.log(`ERROR: Slice not found: ${sliceTitle}`);
            return;
        }
        
        this.log('Processing slice:', slice.title);
        
        const selectedCommands = this.answers.commands || [];
        this.log('Selected commands:', selectedCommands);
        
        if (selectedCommands.length === 0) {
            this.log('No commands selected. Nothing to generate.');
            return;
        }
        
        const boundedContext = slice.context ? slice.context.trim() : 'Core';
        this.log('Bounded context:', boundedContext);
        
        // Generate files for each selected command (like sample generator does)
        selectedCommands.forEach(cmdTitle => {
            this.log(`Generating command: ${cmdTitle}`);
            
            const command = slice.commands?.find(c => c.title === cmdTitle);
            if (!command) {
                this.log(`  Warning: Command "${cmdTitle}" not found. Skipping.`);
                return;
            }
            
            this.log(`  Command found:`, command.title);
            this.log(`  Command fields:`, command.fields ? command.fields.length : 0);
            
            // Build context inline (like sample generator)
            const entity = entityNameFromCommand(command.title);
            
            this.log(`  Entity: ${entity}`);
            
            // Extract events and value objects
            const events = command.dependencies
                ?.filter(dep => dep.type === 'OUTBOUND' && dep.elementType === 'EVENT')
                .map(dep => ({
                    name: toPascalCase(dep.title) + 'Event',
                    title: dep.title,
                    id: dep.id
                })) || [];
            
            const valueObjects = command.fields
                ?.filter(f => f.type === 'Custom' && f.subfields)
                .map(f => ({
                    name: toPascalCase(f.name),
                    fieldName: f.name,
                    fields: f.subfields
                })) || [];
            
            // Build context object with codeGen configuration
            const ctx = {
                // codeGen configuration
                application: this.codeGen.application || 'app/Http/Actions',
                rootPackage: this.codeGen.rootPackage || 'App',
                contextPackage: this.codeGen.contextPackage || 'Core',
                
                // Slice context
                boundedContext: boundedContext,
                aggregate: entity,
                entityName: entity,
                commandName: toPascalCase(command.title) + 'Command',
                commandTitle: command.title,
                verbFolder: toPascalCase(command.title).match(/^([A-Z][a-z]+)/)?.[0] || 'Commands',
                commandHandler: toPascalCase(command.title) + 'CommandHandler',
                
                // Simple flag for HTTP status code and template logic
                isCreate: command.title.toLowerCase().startsWith('create'),
                
                fields: command.fields || [],
                events: events,
                valueObjects: valueObjects,
                repositoryInterface: `${entity}RepositoryInterface`,
                repositoryName: `${entity}Repository`,
                mapperName: `${entity}Mapper`,
                modelName: `${entity}Model`,
                tableName: toSnakeCase(entity) + 's',
                actionName: toPascalCase(command.title) + 'Action',
                requestName: toPascalCase(command.title) + 'Request',
                timestamp: generateTimestamp(),
                commandId: command.id
            };
            
            this.log(`  Context object created:`);
            this.log(`    - boundedContext: ${ctx.boundedContext}`);
            this.log(`    - aggregate: ${ctx.aggregate}`);
            this.log(`    - entityName: ${ctx.entityName}`);
            
            // Pass data directly to writers (like sample generator)
            this._writeCommandFiles(command, ctx);
            
            this.log(`  ✓ ${cmdTitle} generated successfully`);
        });
    }
    
    _writeCommandFiles(command, ctx) {
        // Domain Layer
        this._writeEntity(ctx);
        this._writeValueObjects(ctx);
        this._writeEvents(ctx);
        this._writeRepositoryInterface(ctx);
        
        // Application Layer
        this._writeCommand(ctx);
        this._writeCommandHandler(ctx);
        
        // Infrastructure Layer
        this._writeRepository(ctx);
        this._writeMapper(ctx);
        this._writeModel(ctx);
        this._writeMigration(ctx);
        
        // HTTP Layer
        this._writeAction(ctx);
        this._writeRequest(ctx);
        this._writeDto(ctx);
        this._writeController(ctx);
        this._writeRoute(ctx);
        
        // Tests
        this._writeActionTest(ctx);
        this._writeHandlerTest(ctx);
    }

    _writeSingleStateViewSlice(sliceTitle) {
        // Find slice by title (like sample generator does)
        const slice = this._findSlice(sliceTitle);
        
        if (!slice) {
            this.log(`ERROR: Slice not found: ${sliceTitle}`);
            return;
        }
        
        this.log('Processing slice:', slice.title);
        const selectedReadModels = this.answers.readmodels || [];
        
        if (selectedReadModels.length === 0) {
            this.log('No read models selected. Nothing to generate.');
            return;
        }
        
        // Generate files for each selected read model
        const boundedContext = slice.context ? slice.context.trim() : 'Core';
        
        selectedReadModels.forEach(rmTitle => {
            this.log(`Generating read model: ${rmTitle}`);
            
            const readmodel = slice.readmodels?.find(rm => rm.title === rmTitle);
            if (!readmodel) {
                this.log(`  Warning: Read model "${rmTitle}" not found. Skipping.`);
                return;
            }
            
            // Build context inline
            const entity = toPascalCase(readmodel.title);
            const events = readmodel.dependencies
                ?.filter(dep => dep.type === 'INBOUND' && dep.elementType === 'EVENT')
                .map(dep => ({
                    name: toPascalCase(dep.title) + 'Event',
                    title: dep.title,
                    id: dep.id
                })) || [];
            
            const rmContext = {
                // codeGen configuration
                application: this.codeGen.application || 'app/Http/Actions',
                rootPackage: this.codeGen.rootPackage || 'App',
                contextPackage: this.codeGen.contextPackage || 'Core',
                
                // Slice context
                boundedContext: boundedContext,
                aggregate: entity,
                readModelName: toPascalCase(readmodel.title) + 'ReadModel',
                readModelTitle: readmodel.title,
                queryName: `Get${entity}Query`,
                queryHandler: `Get${entity}QueryHandler`,
                projectionName: `${entity}Projection`,
                actionName: `Get${entity}Action`,
                requestName: `Get${entity}Request`,
                fields: readmodel.fields || [],
                events: events,
                isListElement: readmodel.listElement || false,
                readModelId: readmodel.id
            };
            
            // Domain Layer
            this._writeReadModel(rmContext);
            
            // Application Layer
            this._writeQuery(rmContext);
            this._writeQueryHandler(rmContext);
            this._writeProjection(rmContext);
            
            // HTTP Layer
            this._writeQueryAction(rmContext);
            this._writeQueryRequest(rmContext);
            this._writeDto(rmContext);
            this._writeController(rmContext);
            this._writeRoute(rmContext);
            
            // Tests
            this._writeQueryActionTest(rmContext);
            this._writeQueryHandlerTest(rmContext);
            
            this.log(`  ✓ ${rmTitle} generated successfully`);
        });
    }
    
    // Helper to find slice by title (like sample generator)
    _findSlice(sliceTitle) {
        return config.slices.find((s) => s.title === sliceTitle);
    }

    // Domain Layer Writers
    _writeEntity(ctx) {
        const fs = require('fs');
        const path = require('path');
        const entityPath = this.destinationPath(`src/${ctx.contextPackage}/${ctx.boundedContext}/Domain/Entities/${ctx.entityName}.php`);
        
        // Check if entity exists ON DISK (not just in mem-fs)
        const entityExistsOnDisk = fs.existsSync(entityPath);
        
        if (entityExistsOnDisk) {
            // Entity exists - add new transition method
            // Read from disk directly to avoid Yeoman conflict detection
            let content = fs.readFileSync(entityPath, 'utf8');
            
            // Extract just the verb from command title (e.g., "Archive Restaurant" -> "archive")
            const verb = ctx.commandTitle.split(/\s+/)[0];
            const methodName = verb.toLowerCase();
            
            // Check if method already exists
            if (content.includes(`public function ${methodName}(`)) {
                this.log(`  ⚠ Method ${methodName}() already exists in ${ctx.entityName}, skipping`);
                return;
            }
            
            // Add use statement for event if it doesn't exist
            if (ctx.events.length > 0) {
                const eventUse = `use ${ctx.rootPackage}\\${ctx.contextPackage}\\${ctx.boundedContext}\\${ctx.aggregate}\\Domain\\Events\\${ctx.events[0].name};`;
                if (!content.includes(eventUse)) {
                    // Find the last use statement and insert after it
                    const useRegex = /(use [^;]+;)\n/g;
                    let lastMatch;
                    let match;
                    while ((match = useRegex.exec(content)) !== null) {
                        lastMatch = match;
                    }
                    if (lastMatch) {
                        const insertPos = lastMatch.index + lastMatch[0].length;
                        content = content.slice(0, insertPos) + eventUse + '\n' + content.slice(insertPos);
                    }
                }
            }
            
            // Generate new transition method
            const eventRecording = ctx.events.length > 0 
                ? `\n        $this->recordLast(${ctx.events[0].name}::fromEntity($this));` 
                : '';
            
            const newMethod = `
    public function ${methodName}(): void
    {
        // TODO: Implement ${methodName} logic${eventRecording}
    }
`;
            
            // Find the last closing brace and insert before it
            const lastBraceIndex = content.lastIndexOf('}');
            content = content.slice(0, lastBraceIndex) + newMethod + content.slice(lastBraceIndex);
            
            // Write directly to disk to avoid Yeoman conflict
            fs.writeFileSync(entityPath, content, 'utf8');
            this.log(`  ✓ Added method ${methodName}() to ${ctx.entityName}`);
        } else {
            // Entity doesn't exist - generate full entity from template
            this.fs.copyTpl(
                this.templatePath('domain/Entity.php.tpl'),
                entityPath,
                ctx
            );
            this.log(`  ✓ Created ${ctx.entityName}`);
        }
    }

    _writeValueObjects(ctx) {
        ctx.valueObjects.forEach(vo => {
            const voPath = this.destinationPath(`src/${ctx.contextPackage}/${ctx.boundedContext}/Domain/ValueObjects/${vo.name}.php`);
            
            // Skip if value object already exists (VOs are immutable)
            if (this.fs.exists(voPath)) {
                this.log(`  ⚠ ${vo.name} already exists, skipping`);
                return;
            }
            
            this.fs.copyTpl(
                this.templatePath('domain/ValueObject.php.tpl'),
                voPath,
                { ...ctx, valueObject: vo }
            );
            this.log(`  ✓ Created ${vo.name}`);
        });
    }

    _writeEvents(ctx) {
        ctx.events.forEach(event => {
            const eventPath = this.destinationPath(`src/${ctx.contextPackage}/${ctx.boundedContext}/Domain/Events/${event.name}.php`);
            
            // Always generate events (they might be new for this command)
            // Events are unique snapshots of state changes
            if (this.fs.exists(eventPath)) {
                this.log(`  ⚠ ${event.name} already exists, skipping`);
                return;
            }
            
            this.fs.copyTpl(
                this.templatePath('domain/Event.php.tpl'),
                eventPath,
                { ...ctx, event: event }
            );
            this.log(`  ✓ Created ${event.name}`);
        });
    }

    _writeRepositoryInterface(ctx) {
        const repoInterfacePath = this.destinationPath(`src/${ctx.contextPackage}/${ctx.boundedContext}/Domain/Repositories/${ctx.repositoryInterface}.php`);
        
        // Skip if repository interface already exists (basic getById/store is enough for most cases)
        if (this.fs.exists(repoInterfacePath)) {
            this.log(`  ⚠ ${ctx.repositoryInterface} already exists, skipping`);
            return;
        }
        
        this.fs.copyTpl(
            this.templatePath('domain/RepositoryInterface.php.tpl'),
            repoInterfacePath,
            ctx
        );
        this.log(`  ✓ Created ${ctx.repositoryInterface}`);
    }

    _writeReadModel(ctx) {
        this.fs.copyTpl(
            this.templatePath('domain/ReadModel.php.tpl'),
            this.destinationPath(`src/${ctx.contextPackage}/${ctx.boundedContext}/${ctx.aggregate}/Domain/ReadModels/${ctx.readModelName}.php`),
            ctx
        );
    }

    // Application Layer Writers
    _writeCommand(ctx) {
        this.fs.copyTpl(
            this.templatePath('application/Command.php.tpl'),
            this.destinationPath(`src/${ctx.contextPackage}/${ctx.boundedContext}/Application/Commands/${ctx.verbFolder}/${ctx.commandName}.php`),
            ctx
        );
    }

    _writeCommandHandler(ctx) {
        this.fs.copyTpl(
            this.templatePath('application/CommandHandler.php.tpl'),
            this.destinationPath(`src/${ctx.contextPackage}/${ctx.boundedContext}/Application/Commands/${ctx.verbFolder}/${ctx.commandHandler}.php`),
            ctx
        );
    }

    _writeQuery(ctx) {
        this.fs.copyTpl(
            this.templatePath('application/Query.php.tpl'),
            this.destinationPath(`src/${ctx.contextPackage}/${ctx.boundedContext}/Application/Queries/${ctx.queryName}.php`),
            ctx
        );
    }

    _writeQueryHandler(ctx) {
        this.fs.copyTpl(
            this.templatePath('application/QueryHandler.php.tpl'),
            this.destinationPath(`src/${ctx.contextPackage}/${ctx.boundedContext}/Application/Queries/${ctx.queryHandler}.php`),
            ctx
        );
    }

    _writeProjection(ctx) {
        this.fs.copyTpl(
            this.templatePath('application/Projection.php.tpl'),
            this.destinationPath(`src/${ctx.contextPackage}/${ctx.boundedContext}/Application/Projections/${ctx.projectionName}.php`),
            ctx
        );
    }

    // Infrastructure Layer Writers
    _writeRepository(ctx) {
        const repoPath = this.destinationPath(`src/${ctx.contextPackage}/${ctx.boundedContext}/Infrastructure/Persistence/${ctx.repositoryName}.php`);
        
        // Skip if repository already exists (basic getById/store is enough for STATE_CHANGE)
        if (this.fs.exists(repoPath)) {
            this.log(`  ⚠ ${ctx.repositoryName} already exists, skipping`);
            return;
        }
        
        this.fs.copyTpl(
            this.templatePath('infrastructure/Repository.php.tpl'),
            repoPath,
            ctx
        );
        this.log(`  ✓ Created ${ctx.repositoryName}`);
    }

    _writeMapper(ctx) {
        const mapperPath = this.destinationPath(`src/${ctx.contextPackage}/${ctx.boundedContext}/Infrastructure/Persistence/${ctx.mapperName}.php`);
        
        // Skip if mapper already exists (field mappings should be manually updated if needed)
        if (this.fs.exists(mapperPath)) {
            this.log(`  ⚠ ${ctx.mapperName} already exists, skipping`);
            return;
        }
        
        this.fs.copyTpl(
            this.templatePath('infrastructure/Mapper.php.tpl'),
            mapperPath,
            ctx
        );
        this.log(`  ✓ Created ${ctx.mapperName}`);
    }

    _writeModel(ctx) {
        const modelPath = this.destinationPath(`src/${ctx.contextPackage}/${ctx.boundedContext}/Infrastructure/Persistence/${ctx.modelName}.php`);
        
        // Check if model exists
        if (this.fs.exists(modelPath)) {
            
            // Model exists - update fillable array and @property annotations
            let content = this.fs.read(modelPath);
            
            // Track if we made any changes
            let hasChanges = false;
            
            // Update @property annotations
            ctx.fields.forEach(field => {
                const phpFieldType = this._getPhpType(field.type);
                const propertyDoc = ` * @property ${phpFieldType} $${this._toSnakeCase(field.name)}`;
                
                if (!content.includes(propertyDoc)) {
                    // Find the last @property line and insert after it
                    const propertyRegex = /(\s\*\s@property\s[^\n]+)\n/g;
                    let lastMatch;
                    let match;
                    while ((match = propertyRegex.exec(content)) !== null) {
                        lastMatch = match;
                    }
                    if (lastMatch) {
                        const insertPos = lastMatch.index + lastMatch[0].length;
                        content = content.slice(0, insertPos) + propertyDoc + '\n' + content.slice(insertPos);
                        hasChanges = true;
                    }
                }
            });
            
            // Update $fillable array
            ctx.fields.forEach(field => {
                const snakeName = this._toSnakeCase(field.name);
                const fillableEntry = `'${snakeName}'`;
                
                // Check if field is in fillable array (accounting for whitespace)
                const fillableRegex = new RegExp(`['"]${snakeName}['"]`);
                if (!fillableRegex.test(content)) {
                    // Find the fillable array and add the field
                    const fillableMatch = content.match(/(protected\s+\$fillable\s*=\s*\[)([\s\S]*?)(\];)/);
                    if (fillableMatch) {
                        const beforeArray = fillableMatch[1];
                        const arrayContent = fillableMatch[2];
                        const afterArray = fillableMatch[3];
                        
                        // Add new field to array (with proper indentation)
                        const newArrayContent = arrayContent.trimEnd() + ',\n        ' + fillableEntry;
                        const newFillable = beforeArray + newArrayContent + '\n    ' + afterArray;
                        
                        content = content.replace(
                            /protected\s+\$fillable\s*=\s*\[[\s\S]*?\];/,
                            newFillable
                        );
                        hasChanges = true;
                    }
                }
            });
            
            if (hasChanges) {
                this.fs.write(modelPath, content);
                this.log(`  ✓ Updated ${ctx.modelName} with new fields`);
            } else {
                this.log(`  ⚠ ${ctx.modelName} already up to date`);
            }
        } else {
            // Model doesn't exist, create it
            this.fs.copyTpl(
                this.templatePath('infrastructure/Model.php.tpl'),
                modelPath,
                ctx
            );
            this.log(`  ✓ Created ${ctx.modelName}`);
        }
    }

    _writeMigration(ctx) {
        this.fs.copyTpl(
            this.templatePath('infrastructure/Migration.php.tpl'),
            this.destinationPath(`database/migrations/${ctx.timestamp}_create_${ctx.tableName}_table.php`),
            ctx
        );
    }

    // HTTP Layer Writers
    _writeAction(ctx) {
        this.fs.copyTpl(
            this.templatePath('http/Action.php.tpl'),
            // Use the first verb from the command name for the folder. E.g., "Create" in "CreateRestaurantCommand"
            this.destinationPath(
                (() => {
                    // Extracts first capitalized word from command name (assumes PascalCase, ends with 'Command')
                    const match = ctx.commandName.match(/^([A-Z][a-z]*)/);
                    const verbFolder = match ? match[1] : 'Action';
                    return `${ctx.application}/${ctx.boundedContext}/${verbFolder}/${ctx.actionName}.php`;
                })()
            ),
            ctx
        );
    }

    _writeRequest(ctx) {
        this.fs.copyTpl(
            this.templatePath('http/Request.php.tpl'),
            // Use the first verb from the command name for the folder. E.g., "Create" in "CreateRestaurantCommand"
            this.destinationPath(
                (() => {
                    // Extracts first capitalized word from command name (assumes PascalCase, ends with 'Command')
                    const match = ctx.commandName.match(/^([A-Z][a-z]*)/);
                    const verbFolder = match ? match[1] : 'Action';
                    return `${ctx.application}/${ctx.boundedContext}/${verbFolder}/${ctx.requestName}.php`;
                })()
            ),
            ctx
        );
    }

    _writeDto(ctx) {
        // Generate DTO name from request name (e.g., CreateRestaurantRequest -> CreateRestaurantDto)
        const dtoName = ctx.requestName.replace('Request', 'Dto');
        
        this.fs.copyTpl(
            this.templatePath('http/Dto.php.tpl'),
            // Use the first verb from the command name for the folder. E.g., "Create" in "CreateRestaurantCommand"
            this.destinationPath(
                (() => {
                    // Extracts first capitalized word from command name (assumes PascalCase, ends with 'Command')
                    const match = (ctx.commandName || ctx.queryName).match(/^([A-Z][a-z]*)/);
                    const verbFolder = match ? match[1] : 'Action';
                    return `${ctx.application}/${ctx.boundedContext}/${verbFolder}/${dtoName}.php`;
                })()
            ),
            ctx
        );
    }

    _writeController(ctx) {
        const fs = require('fs');
        const path = require('path');
        
        // Handle both commands (STATE_CHANGE) and queries (STATE_VIEW)
        const actionNameForMatch = ctx.commandName || ctx.queryName;
        
        // Extract verb folder for use statements
        const match = actionNameForMatch.match(/^([A-Z][a-z]*)/);
        const verbFolder = match ? match[1] : 'Action';
        
        // Add verb folder to context
        ctx.verbFolder = verbFolder;
        
        // Extract just the verb for method name (e.g., "Archive Restaurant" -> "archive")
        const title = ctx.commandTitle || ctx.queryName || ctx.readModelName;
        const verb = title.split(/\s+/)[0];
        const methodName = verb.toLowerCase();
        
        ctx.methodName = methodName;
        ctx.controllerName = `${ctx.boundedContext.replace(/\s+/g, '')}Controller`;
        
        const controllerPath = this.destinationPath(`${ctx.application}/${ctx.boundedContext}/${ctx.controllerName}.php`);
        
        // Check if controller exists ON DISK
        const controllerExistsOnDisk = fs.existsSync(controllerPath);
        
        if (controllerExistsOnDisk) {
            // Controller exists, append new method
            // Read from disk directly to avoid Yeoman conflict detection
            let content = fs.readFileSync(controllerPath, 'utf8');
            
            // Check if method already exists
            if (content.includes(`public function ${methodName}(`)) {
                this.log(`  ⚠ Method ${methodName} already exists in ${ctx.controllerName}, skipping`);
                return;
            }
            
            // Add use statements if they don't exist
            const actionUse = `use ${ctx.application.replace(/\//g, '\\')}\\${ctx.boundedContext}\\${verbFolder}\\${ctx.actionName};`;
            const requestUse = `use ${ctx.application.replace(/\//g, '\\')}\\${ctx.boundedContext}\\${verbFolder}\\${ctx.requestName};`;
            
            if (!content.includes(actionUse)) {
                // Find the last use statement and insert after it
                const useRegex = /(use [^;]+;)\n/g;
                let lastMatch;
                let match;
                while ((match = useRegex.exec(content)) !== null) {
                    lastMatch = match;
                }
                if (lastMatch) {
                    const insertPos = lastMatch.index + lastMatch[0].length;
                    content = content.slice(0, insertPos) + actionUse + '\n' + content.slice(insertPos);
                }
            }
            
            if (!content.includes(requestUse)) {
                // Find the last use statement and insert after it
                const useRegex = /(use [^;]+;)\n/g;
                let lastMatch;
                let match;
                while ((match = useRegex.exec(content)) !== null) {
                    lastMatch = match;
                }
                if (lastMatch) {
                    const insertPos = lastMatch.index + lastMatch[0].length;
                    content = content.slice(0, insertPos) + requestUse + '\n' + content.slice(insertPos);
                }
            }
            
            // Generate new method
            const newMethod = `
    public function ${methodName}(${ctx.requestName} $request, ${ctx.actionName} $action): JsonResponse
    {
        $result = $action($request->getDto());
        return response()->json($result, ${ctx.isCreate ? '201' : '200'});
    }
`;
            
            // Find the last closing brace and insert before it
            const lastBraceIndex = content.lastIndexOf('}');
            content = content.slice(0, lastBraceIndex) + newMethod + content.slice(lastBraceIndex);
            
            // Write directly to disk to avoid Yeoman conflict
            fs.writeFileSync(controllerPath, content, 'utf8');
            this.log(`  ✓ Added method ${methodName} to ${ctx.controllerName}`);
        } else {
            // Controller doesn't exist, create it
            this.fs.copyTpl(
                this.templatePath('http/Controller.php.tpl'),
                controllerPath,
                ctx
            );
            this.log(`  ✓ Created ${ctx.controllerName}`);
        }
    }

    _writeRoute(ctx) {
        const fs = require('fs');
        const routePath = this.destinationPath('routes/api.php');
        
        // Check if routes file exists
        if (!fs.existsSync(routePath)) {
            this.log('  ⚠ routes/api.php not found, skipping route generation');
            return;
        }
        
        // Read routes file
        let content = fs.readFileSync(routePath, 'utf8');
        
        // Extract info from context
        const controllerName = ctx.controllerName || `${ctx.boundedContext.replace(/\s+/g, '')}Controller`;
        const methodName = ctx.methodName;
        
        // Determine HTTP method: GET for queries, POST for commands
        const isQuery = ctx.queryName !== undefined;
        const httpMethod = isQuery ? 'get' : 'post';
        
        // Convert bounded context to kebab-case for route path
        const routePrefix = this._toKebabCase(ctx.boundedContext);
        const routePath_url = `/${routePrefix}/${methodName}`;
        
        // Controller use statement
        const controllerUse = `use ${ctx.application.replace(/\//g, '\\')}\\${ctx.boundedContext}\\${controllerName};`;
        
        // Check if use statement exists
        if (!content.includes(controllerUse)) {
            // Find the last use statement and insert after it
            const useRegex = /(use [^;]+;)\n/g;
            let lastMatch;
            let match;
            while ((match = useRegex.exec(content)) !== null) {
                lastMatch = match;
            }
            if (lastMatch) {
                const insertPos = lastMatch.index + lastMatch[0].length;
                content = content.slice(0, insertPos) + controllerUse + '\n' + content.slice(insertPos);
                this.log(`  ✓ Added use statement for ${controllerName}`);
            }
        }
        
        // Route statement
        const routeStatement = `    Route::${httpMethod}('${routePath_url}', [${controllerName}::class, '${methodName}']);`;
        
        // Check if route already exists
        if (content.includes(routeStatement) || content.includes(`'${routePath_url}'`) && content.includes(`'${methodName}'`)) {
            this.log(`  ⚠ Route ${routePath_url} already exists, skipping`);
            return;
        }
        
        // Find the comment for this bounded context or add the route before the closing brace
        const boundedContextComment = `    // ${ctx.boundedContext} endpoints`;
        
        if (content.includes(boundedContextComment)) {
            // Find this comment and add route after it
            const commentIndex = content.indexOf(boundedContextComment);
            // Find the next line after the comment
            const nextLineIndex = content.indexOf('\n', commentIndex) + 1;
            content = content.slice(0, nextLineIndex) + routeStatement + '\n' + content.slice(nextLineIndex);
            this.log(`  ✓ Added route ${routePath_url} to ${controllerName}::${methodName}`);
        } else {
            // Add comment and route before the last closing brace of the middleware group
            // Find the closing }); pattern (middleware group end)
            const closingPattern = /\n(}\);)\s*$/;
            const match = content.match(closingPattern);
            
            if (match) {
                const insertPos = content.lastIndexOf(match[1]);
                const newSection = `\n${boundedContextComment}\n${routeStatement}\n\n`;
                content = content.slice(0, insertPos) + newSection + content.slice(insertPos);
                this.log(`  ✓ Added route ${routePath_url} to ${controllerName}::${methodName}`);
            } else {
                this.log('  ⚠ Could not find middleware group closing, skipping route');
                return;
            }
        }
        
        // Write back to disk
        fs.writeFileSync(routePath, content, 'utf8');
    }

    _writeQueryAction(ctx) {
        this.fs.copyTpl(
            this.templatePath('http/QueryAction.php.tpl'),
            // Use the first verb from the command name for the folder. E.g., "Get" in "GetUserCommand"
            this.destinationPath(
                (() => {
                    // Extracts first capitalized word from command name (assumes PascalCase, ends with 'Command')
                    const match = ctx.commandName.match(/^([A-Z][a-z]*)/);
                    const verbFolder = match ? match[1] : 'Action';
                    return `${ctx.application}/${ctx.boundedContext}/${verbFolder}${ctx.actionName.replace(/^Get|Create|Update|Delete/, '')}.php`;
                })()
            ),
            ctx
        );
    }

    _writeQueryRequest(ctx) {
        this.fs.copyTpl(
            this.templatePath('http/QueryRequest.php.tpl'),
            // Use the first verb from the command name for the folder. E.g., "Get" in "GetUserCommand"
            this.destinationPath(
                (() => {
                    // Extracts first capitalized word from command name (assumes PascalCase, ends with 'Command')
                    const match = ctx.commandName.match(/^([A-Z][a-z]*)/);
                    const verbFolder = match ? match[1] : 'Action';
                    return `${ctx.application}/${ctx.boundedContext}/${verbFolder}/${ctx.requestName}.php`;
                })()
            ),
            ctx
        );
    }

    // Test Writers
    _writeActionTest(ctx) {
        // Place test in Apps/Api structure (HTTP layer)
        const testPath = this.destinationPath(`tests/Feature/${ctx.application}/${ctx.boundedContext}/${ctx.actionName}Test.php`);
        
        this.fs.copyTpl(
            this.templatePath('tests/ActionTest.php.tpl'),
            testPath,
            ctx
        );
        this.log(`  ✓ Created ${ctx.actionName}Test`);
    }

    _writeHandlerTest(ctx) {
        // Place test in Src structure (Application layer)
        const testPath = this.destinationPath(`tests/Feature/Src/${ctx.contextPackage}/${ctx.boundedContext}/Application/Commands/${ctx.verbFolder}/${ctx.commandHandler}Test.php`);
        
        this.fs.copyTpl(
            this.templatePath('tests/HandlerTest.php.tpl'),
            testPath,
            ctx
        );
        this.log(`  ✓ Created ${ctx.commandHandler}Test`);
    }

    _writeQueryActionTest(ctx) {
        // Place test in Apps/Api structure (HTTP layer)
        const testPath = this.destinationPath(`tests/Feature/${ctx.application}/${ctx.boundedContext}/${ctx.actionName}Test.php`);
        
        this.fs.copyTpl(
            this.templatePath('tests/QueryActionTest.php.tpl'),
            testPath,
            ctx
        );
        this.log(`  ✓ Created ${ctx.actionName}Test`);
    }

    _writeQueryHandlerTest(ctx) {
        // Place test in Src structure (Application layer)
        const testPath = this.destinationPath(`tests/Feature/Src/${ctx.contextPackage}/${ctx.boundedContext}/Application/Queries/${ctx.verbFolder}/${ctx.queryHandler}Test.php`);
        
        this.fs.copyTpl(
            this.templatePath('tests/QueryHandlerTest.php.tpl'),
            testPath,
            ctx
        );
        this.log(`  ✓ Created ${ctx.queryHandler}Test`);
    }

    // === Helper Methods for Smart Updates ===
    
    _toCamelCase(str) {
        if (!str) return '';
        const pascal = str
            .split(/[\s_-]+/)
            .map(word => word.charAt(0).toUpperCase() + word.slice(1).toLowerCase())
            .join('');
        return pascal.charAt(0).toLowerCase() + pascal.slice(1);
    }

    _toSnakeCase(str) {
        if (!str) return '';
        return str
            .replace(/([A-Z])/g, '_$1')
            .toLowerCase()
            .replace(/^_/, '')
            .replace(/\s+/g, '_');
    }

    _toKebabCase(str) {
        if (!str) return '';
        return str
            .replace(/([A-Z])/g, '-$1')
            .toLowerCase()
            .replace(/^-/, '')
            .replace(/\s+/g, '-');
    }

    _getPhpType(type) {
        if (!type) return 'mixed';
        const t = type.toLowerCase();
        if (t === 'string') return 'string';
        if (t === 'int' || t === 'integer' || t === 'long') return 'int';
        if (t === 'double' || t === 'float') return 'float';
        if (t === 'bool' || t === 'boolean') return 'bool';
        if (t === 'uuid' || t === 'ulid') return 'string';
        if (t === 'date' || t === 'datetime') return 'int';
        return 'mixed';
    }
};

// === Helper Functions ===

function sliceTitle(title) {
    return title ? title.replace(/^slice:\s*/i, '').trim() : '';
}

function toPascalCase(str) {
    if (!str) return '';
    return str
        .split(/[\s_-]+/)
        .map(word => word.charAt(0).toUpperCase() + word.slice(1).toLowerCase())
        .join('');
}

function toCamelCase(str) {
    const pascal = toPascalCase(str);
    return pascal.charAt(0).toLowerCase() + pascal.slice(1);
}

function toSnakeCase(str) {
    if (!str) return '';
    return str
        .replace(/([A-Z])/g, '_$1')
        .toLowerCase()
        .replace(/^_/, '')
        .replace(/\s+/g, '_');
}

function entityNameFromCommand(commandTitle) {
    // Remove action verbs like Create, Update, Delete, Archive
    return toPascalCase(commandTitle.replace(/^(Create|Update|Delete|Archive|Activate|Deactivate)\s+/i, ''));
}

function buildContext(slice, sliceType) {
    if (!slice) {
        throw new Error('buildContext called with undefined slice');
    }
    
    const context = slice.context || 'Core';
    const cleanSliceTitle = sliceTitle(slice.title);
    
    const result = {
        sliceType: sliceType,
        sliceTitle: cleanSliceTitle,
        sliceId: slice.id,
        boundedContext: context.trim(),
        context: context.trim()
    };
    
    console.log('buildContext result:', result);
    return result;
}

function buildCommandContext(command, baseContext) {
    console.log('buildCommandContext called');
    console.log('  command:', command ? command.title : 'undefined');
    console.log('  baseContext:', baseContext);
    
    if (!command) {
        throw new Error('buildCommandContext called with undefined command');
    }
    if (!baseContext) {
        throw new Error('buildCommandContext called with undefined baseContext');
    }
    
    const entity = entityNameFromCommand(command.title);
    const cmdName = toPascalCase(command.title) + 'Command';
    
    console.log('  entity:', entity);
    console.log('  cmdName:', cmdName);
    
    // Extract events from dependencies
    const events = command.dependencies
        ?.filter(dep => dep.type === 'OUTBOUND' && dep.elementType === 'EVENT')
        .map(dep => ({
            name: toPascalCase(dep.title) + 'Event',
            title: dep.title,
            id: dep.id
        })) || [];
    
    // Extract value objects from custom fields
    const valueObjects = command.fields
        ?.filter(f => f.type === 'Custom' && f.subfields)
        .map(f => ({
            name: toPascalCase(f.name),
            fieldName: f.name,
            fields: f.subfields
        })) || [];
    
    const result = {
        ...baseContext,
        aggregate: entity,
        entityName: entity,
        commandName: cmdName,
        commandTitle: command.title,
        verbFolder: cmdName.match(/^([A-Z][a-z]+)/)?.[0] || 'Commands',
        commandHandler: cmdName + 'Handler',
        commandType: cmdType,
        isCreate: cmdType === 'create',
        isUpdate: cmdType === 'update',
        isDelete: cmdType === 'delete',
        isTransition: cmdType === 'transition',
        
        // Repository
        repositoryInterface: `${entity}RepositoryInterface`,
        repositoryName: `${entity}Repository`,
        mapperName: `${entity}Mapper`,
        modelName: `${entity}Model`,
        tableName: toSnakeCase(entity) + 's',
        
        // HTTP
        actionName: toPascalCase(command.title) + 'Action',
        requestName: toPascalCase(command.title) + 'Request',
        
        // Data
        fields: command.fields || [],
        events: events,
        valueObjects: valueObjects,
        
        // Metadata
        timestamp: generateTimestamp(),
        commandId: command.id
    };
    
    console.log('buildCommandContext result has boundedContext:', result.boundedContext);
    console.log('buildCommandContext full result:', JSON.stringify(result, null, 2));
    return result;
}

function buildReadModelContext(readmodel, baseContext) {
    if (!readmodel) {
        throw new Error('buildReadModelContext called with undefined readmodel');
    }
    if (!baseContext) {
        throw new Error('buildReadModelContext called with undefined baseContext');
    }
    
    const rmName = toPascalCase(readmodel.title) + 'ReadModel';
    const entity = toPascalCase(readmodel.title);
    
    // Extract events that this read model listens to
    const events = readmodel.dependencies
        ?.filter(dep => dep.type === 'INBOUND' && dep.elementType === 'EVENT')
        .map(dep => ({
            name: toPascalCase(dep.title) + 'Event',
            title: dep.title,
            id: dep.id
        })) || [];
    
    return {
        ...baseContext,
        aggregate: entity,
        readModelName: rmName,
        readModelTitle: readmodel.title,
        queryName: `Get${entity}Query`,
        queryHandler: `Get${entity}QueryHandler`,
        projectionName: `${entity}Projection`,
        
        // HTTP
        actionName: `Get${entity}Action`,
        requestName: `Get${entity}Request`,
        
        // Data
        fields: readmodel.fields || [],
        events: events,
        isListElement: readmodel.listElement || false,
        
        // Metadata
        readModelId: readmodel.id
    };
}

function generateTimestamp() {
    const now = new Date();
    const year = now.getFullYear();
    const month = String(now.getMonth() + 1).padStart(2, '0');
    const day = String(now.getDate()).padStart(2, '0');
    const hour = String(now.getHours()).padStart(2, '0');
    const minute = String(now.getMinutes()).padStart(2, '0');
    const second = String(now.getSeconds()).padStart(2, '0');
    return `${year}_${month}_${day}_${hour}${minute}${second}`;
}
