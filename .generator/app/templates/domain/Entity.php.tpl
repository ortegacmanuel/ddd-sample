<?php

declare(strict_types=1);

namespace <%= rootPackage %>\<%= contextPackage %>\<%= boundedContext %>\Domain\Entities;

use <%= rootPackage %>\<%= contextPackage %>\Shared\Framework\Domain\Entities\BaseEntity;

final class <%= entityName %> extends BaseEntity
{
    public function __construct(
<% fields.forEach(function(field, index) { -%>
        <%- field.idAttribute ? 'public readonly' : 'public' %> <%- field.type === 'Custom' ? toPascalCase(field.name) : phpType(field.type) %> $<%= field.name %><%= index < fields.length - 1 ? ',' : '' %>
<% }); -%>
    ) {
    }

    public function <%= getMethodName(commandTitle) %>(<%= getMethodParams(commandTitle, fields) %>): <%= getMethodReturnType(commandTitle) %> {
<%= getMethodBody(commandTitle, fields, events) %>
        // TODO: Implement <%= getMethodName(commandTitle) %> logic
    }
}

<%
function phpType(type) {
    if (!type) return 'mixed';
    const t = type.toLowerCase();
    if (t === 'string') return 'string';
    if (t === 'int' || t === 'integer' || t === 'long') return 'int';
    if (t === 'double' || t === 'float') return 'float';
    if (t === 'bool' || t === 'boolean') return 'bool';
    if (t === 'uuid') return 'string';
    if (t === 'date' || t === 'datetime') return '\\DateTimeImmutable';
    return 'mixed';
}

function toPascalCase(str) {
    return str.split(/[\s_-]+/).map(w => w.charAt(0).toUpperCase() + w.slice(1).toLowerCase()).join('');
}

function toCamelCase(str) {
    const pascal = toPascalCase(str);
    return pascal.charAt(0).toLowerCase() + pascal.slice(1);
}

function getMethodName(commandTitle) {
    // Extract verb from command title (e.g., "Create Restaurant" -> "create")
    const verb = commandTitle.split(/\s+/)[0];
    return verb.toLowerCase();
}

function getMethodParams(commandTitle, fields) {
    const verb = commandTitle.split(/\s+/)[0].toLowerCase();
    
    if (verb === 'create') {
        // For create: all fields as parameters
        return fields.map(f => {
            const type = f.type === 'Custom' ? toPascalCase(f.name) : phpType(f.type);
            return `${type} $${f.name}`;
        }).join(', ');
    } else if (verb === 'update') {
        // For update: only non-ID fields as parameters
        return fields.filter(f => !f.idAttribute).map(f => {
            const type = f.type === 'Custom' ? toPascalCase(f.name) : phpType(f.type);
            return `${type} $${f.name}`;
        }).join(', ');
    } else {
        // For transitions/delete: no parameters (state changes are internal)
        return '';
    }
}

function getMethodReturnType(commandTitle) {
    const verb = commandTitle.split(/\s+/)[0].toLowerCase();
    return verb === 'create' ? 'self' : 'void';
}

function getMethodBody(commandTitle, fields, events) {
    const verb = commandTitle.split(/\s+/)[0].toLowerCase();
    
    if (verb === 'create') {
        // Static factory method
        let body = '        $instance = new self(\n';
        body += fields.map(f => `            ${f.name}: $${f.name}`).join(',\n');
        body += '\n        );';
        if (events.length > 0) {
            body += `\n        $instance->recordLast(${events[0].name}::fromEntity($instance));`;
        }
        body += '\n        return $instance;';
        return body;
    } else if (verb === 'update') {
        // Update method
        let body = fields.filter(f => !f.idAttribute).map(f => 
            `        $this->${f.name} = $${f.name};`
        ).join('\n');
        if (events.length > 0) {
            body += `\n        $this->recordLast(${events[0].name}::fromEntity($this));`;
        }
        return body;
    } else {
        // Transition/delete method
        let body = `        // TODO: Implement ${verb} logic`;
        if (events.length > 0) {
            body += `\n        $this->recordLast(${events[0].name}::fromEntity($this));`;
        }
        return body;
    }
}
%>

