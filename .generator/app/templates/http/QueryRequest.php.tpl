<?php

declare(strict_types=1);

namespace <%= application.replace(/\//g, "\\") %>\<%= boundedContext %>\<%= aggregate %>\<%= toPascalCase(queryName) %>;

<% if (!isListElement) { %>
<% const idField = fields.find(f => f.idAttribute); %>
<% if (idField && idField.type === 'Custom') { %>
use <%= rootPackage %>\<%= contextPackage %>\<%= boundedContext %>\<%= aggregate %>\Domain\ValueObjects\<%= toPascalCase(idField.name) %>;
<% } else if (idField) { %>
use <%= rootPackage %>\<%= contextPackage %>\<%= boundedContext %>\<%= aggregate %>\Domain\ValueObjects\<%= aggregate %>Id;
<% } %>
<% } %>
use App\Http\Requests\AbstractFormRequest;

final class <%= requestName %> extends AbstractFormRequest
{
<% if (!isListElement) { %>
    public function getDto(): <%= requestName.replace('Request', 'Dto') %>
    {
<% const idField = fields.find(f => f.idAttribute); %>
        return new <%= requestName.replace('Request', 'Dto') %>(
            <%= idField.name %>: new <%= toPascalCase(idField.name) %>($this->getHelper()->getString('<%= toSnakeCase(idField.name) %>'))
        );
    }
<% } else { %>
    // List query, no DTO needed
<% } %>
}

<%
function toPascalCase(str) {
    return str.split(/[\s_-]+/).map(w => w.charAt(0).toUpperCase() + w.slice(1).toLowerCase()).join('');
}

function toSnakeCase(str) {
    return str.replace(/([A-Z])/g, '_$1').toLowerCase().replace(/^_/, '');
}
%>

