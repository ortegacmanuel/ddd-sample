<?php

declare(strict_types=1);

namespace <%= rootPackage %>\<%= contextPackage %>\<%= boundedContext %>\<%= aggregate %>\Application\Queries\<%= toPascalCase(queryName) %>;

<% const idField = fields.find(f => f.idAttribute); %>
<% if (idField && idField.type === 'Custom') { %>
use <%= rootPackage %>\<%= contextPackage %>\<%= boundedContext %>\<%= aggregate %>\Domain\ValueObjects\<%= toPascalCase(idField.name) %>;
<% } else if (idField) { %>
use <%= rootPackage %>\<%= contextPackage %>\<%= boundedContext %>\<%= aggregate %>\Domain\ValueObjects\<%= aggregate %>Id;
<% } %>
use <%= rootPackage %>\<%= contextPackage %>\Shared\Framework\Infrastructure\Bus\QueryBus\QueryInterface;

/**
 * @see <%= queryHandler %>
 */
final readonly class <%= queryName %> implements QueryInterface
{
<% if (!isListElement && idField) { %>
    public function __construct(
        public <%- idField.type === 'Custom' ? toPascalCase(idField.name) : aggregate + 'Id' %> $<%= idField.name %>
    ) {
    }
<% } %>
}

<%
function toPascalCase(str) {
    return str.split(/[\s_-]+/).map(w => w.charAt(0).toUpperCase() + w.slice(1).toLowerCase()).join('');
}
%>

