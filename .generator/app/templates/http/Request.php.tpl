<?php

declare(strict_types=1);

namespace <%= application.replace(/\//g, "\\") %>\<%= boundedContext %>\<%= verbFolder %>;

<% valueObjects.forEach(function(vo) { %>
use <%= rootPackage %>\<%= contextPackage %>\<%= boundedContext %>\<%= aggregate %>\Domain\ValueObjects\<%= vo.name %>;
<% }); %>
<% fields.forEach(function(field) { %>
<% if (field.name.toLowerCase().includes('id') && field.type === 'UUID') { %>
use <%= rootPackage %>\<%= contextPackage %>\<%= boundedContext %>\<%= aggregate %>\Domain\ValueObjects\<%= toPascalCase(field.name) %>;
<% } %>
<% }); %>
use Apps\Shared\Http\AbstractFormRequest;

final class <%= requestName %> extends AbstractFormRequest
{
    public function getDto(): <%= requestName.replace('Request', 'Dto') %>
    {
        return new <%= requestName.replace('Request', 'Dto') %>(
<% fields.forEach(function(field, index) { -%>
<% if (field.type === 'Custom' && field.subfields) { %>
            <%= field.name %>: new <%= toPascalCase(field.name) %>(
<% field.subfields.forEach(function(subfield, subIndex) { -%>
                <%= subfield.name %>: $this->getHelper()->get<%= getHelperMethod(subfield.type) %>('<%= toSnakeCase(field.name) %>_<%= toSnakeCase(subfield.name) %>')<%= subIndex < field.subfields.length - 1 ? ',' : '' %>
<% }); -%>
            )<%= index < fields.length - 1 ? ',' : '' %>
<% } else if (field.name.toLowerCase().includes('id') && field.type === 'UUID') { %>
            <%= field.name %>: new <%= toPascalCase(field.name) %>($this->getHelper()->getString('<%= toSnakeCase(field.name) %>'))<%= index < fields.length - 1 ? ',' : '' %>
<% } else { %>
            <%= field.name %>: $this->getHelper()->get<%= getHelperMethod(field.type) %>('<%= toSnakeCase(field.name) %>')<%= index < fields.length - 1 ? ',' : '' %>
<% } %>
<% }); -%>
        );
    }
}

<%
function toPascalCase(str) {
    if (!str) return '';
    // Handle camelCase by splitting on capital letters
    const words = str.replace(/([A-Z])/g, ' $1').split(/[\s_-]+/);
    return words.map(w => w.charAt(0).toUpperCase() + w.slice(1).toLowerCase()).join('');
}

function toSnakeCase(str) {
    return str.replace(/([A-Z])/g, '_$1').toLowerCase().replace(/^_/, '');
}

function getHelperMethod(type) {
    if (!type) return 'String';
    const t = type.toLowerCase();
    if (t === 'string' || t === 'uuid') return 'String';
    if (t === 'int' || t === 'integer' || t === 'long') return 'Int';
    if (t === 'double' || t === 'float') return 'Float';
    if (t === 'bool' || t === 'boolean') return 'Bool';
    return 'String';
}
%>

