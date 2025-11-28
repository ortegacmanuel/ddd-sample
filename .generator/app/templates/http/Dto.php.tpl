<?php

declare(strict_types=1);

namespace <%= application.replace(/\//g, "\\") %>\<%= boundedContext %>\<%= verbFolder %>;

<% valueObjects.forEach(function(vo) { %>
use <%= rootPackage %>\<%= contextPackage %>\<%= boundedContext %>\<%= aggregate %>\Domain\ValueObjects\<%= vo.name %>;
<% }); %>

final readonly class <%= requestName.replace('Request', 'Dto') %>
{
    public function __construct(
<% fields.forEach(function(field, index) { -%>
        public <%- field.type === 'Custom' ? toPascalCase(field.name) : phpType(field.type) %> $<%= field.name %><%= index < fields.length - 1 ? ',' : '' %>
<% }); -%>
    ) {
    }
}

<%
function toPascalCase(str) {
    return str.split(/[\s_-]+/).map(w => w.charAt(0).toUpperCase() + w.slice(1).toLowerCase()).join('');
}

function phpType(type) {
    if (!type) return 'mixed';
    const t = type.toLowerCase();
    if (t === 'string' || t === 'uuid') return 'string';
    if (t === 'int' || t === 'integer' || t === 'long') return 'int';
    if (t === 'double' || t === 'float') return 'float';
    if (t === 'bool' || t === 'boolean') return 'bool';
    if (t === 'date' || t === 'datetime') return '\\DateTimeImmutable';
    return 'mixed';
}
%>

