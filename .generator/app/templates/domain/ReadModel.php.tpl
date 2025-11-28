<?php

declare(strict_types=1);

namespace <%= rootPackage %>\<%= contextPackage %>\<%= boundedContext %>\<%= aggregate %>\Domain\ReadModels;

final readonly class <%= readModelName %>
{
    public function __construct(
<% fields.forEach(function(field, index) { -%>
        public <%- phpType(field.type) %> $<%= field.name %><%= index < fields.length - 1 ? ',' : '' %>
<% }); -%>
    ) {
    }

    public function toArray(): array
    {
        return [
<% fields.forEach(function(field, index) { -%>
            '<%= field.name %>' => $this-><%= field.name %><%= index < fields.length - 1 ? ',' : '' %>
<% }); -%>
        ];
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
%>

