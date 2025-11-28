<?php

declare(strict_types=1);

namespace <%= rootPackage %>\<%= contextPackage %>\<%= boundedContext %>\Infrastructure\Persistence;

use <%= rootPackage %>\<%= contextPackage %>\<%= boundedContext %>\Domain\Entities\<%= entityName %>;
<% valueObjects.forEach(function(vo) { %>
use <%= rootPackage %>\<%= contextPackage %>\<%= boundedContext %>\Domain\ValueObjects\<%= vo.name %>;
<% }); %>
use <%= rootPackage %>\<%= contextPackage %>\Shared\Framework\Helpers\MixedHelper;
use stdClass;

final class <%= mapperName %>
{
    /**
     * Maps a <%= modelName %> to a <%= entityName %> entity
     */
    public function hydrate(<%= modelName %>|stdClass $model): <%= entityName %>
    {
        return new <%= entityName %>(
<% fields.forEach(function(field, index) { -%>
<% if (field.type === 'Custom' && field.subfields) { %>
            <%= field.name %>: new <%= toPascalCase(field.name) %>(
<% field.subfields.forEach(function(subfield, subIndex) { -%>
                <%= subfield.name %>: MixedHelper::get<%= getHelperMethod(subfield.type) %>($model-><%= toSnakeCase(field.name) %>_<%= toSnakeCase(subfield.name) %>)<%= subIndex < field.subfields.length - 1 ? ',' : '' %>
<% }); -%>
            )<%= index < fields.length - 1 ? ',' : '' %>
<% } else if (field.type === 'UUID' || field.name.toLowerCase().includes('id')) { %>
            <%= field.name %>: new <%= toPascalCase(field.name) %>(MixedHelper::getString($model-><%= toSnakeCase(field.name) %>))<%= index < fields.length - 1 ? ',' : '' %>
<% } else { %>
            <%= field.name %>: MixedHelper::get<%= getHelperMethod(field.type) %>($model-><%= toSnakeCase(field.name) %>)<%= index < fields.length - 1 ? ',' : '' %>
<% } %>
<% }); -%>
        )->hydrated();
    }

    /**
     * Maps a <%= entityName %> entity to an array for database storage
     *
     * @return array<string, mixed>
     */
    public function extract(<%= entityName %> $entity): array
    {
        return [
<% fields.forEach(function(field, index) { -%>
<% if (field.type === 'Custom' && field.subfields) { %>
<% field.subfields.forEach(function(subfield, subIndex) { -%>
            '<%= toSnakeCase(field.name) %>_<%= toSnakeCase(subfield.name) %>' => $entity-><%= field.name %>-><%= subfield.name %><%= subIndex === 0 && field.name.toLowerCase().includes('id') ? '->value' : '' %>,
<% }); -%>
<% } else if (field.name.toLowerCase().includes('id') && field.type === 'UUID') { %>
            '<%= toSnakeCase(field.name) %>' => $entity-><%= field.name %>->value(),
<% } else { %>
            '<%= toSnakeCase(field.name) %>' => $entity-><%= field.name %>,
<% } %>
<% }); -%>
        ];
    }
}

<%
function toPascalCase(str) {
    return str.split(/[\s_-]+/).map(w => w.charAt(0).toUpperCase() + w.slice(1).toLowerCase()).join('');
}

function toSnakeCase(str) {
    return str.replace(/([A-Z])/g, '_$1').toLowerCase().replace(/^_/, '');
}

function getHelperMethod(type) {
    if (!type) return 'String';
    const t = type.toLowerCase();
    if (t === 'string') return 'String';
    if (t === 'int' || t === 'integer' || t === 'long') return 'Int';
    if (t === 'double' || t === 'float') return 'Float';
    if (t === 'bool' || t === 'boolean') return 'Bool';
    return 'String';
}
%>

