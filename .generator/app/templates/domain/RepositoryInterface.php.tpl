<?php

declare(strict_types=1);

namespace <%= rootPackage %>\<%= contextPackage %>\<%= boundedContext %>\<%= aggregate %>\Domain\Repositories;

use <%= rootPackage %>\<%= contextPackage %>\<%= boundedContext %>\<%= aggregate %>\Domain\Entities\<%= entityName %>;
<%
const idField = fields.find(f => f.idAttribute);
const idType = idField ? (idField.type === 'Custom' ? toPascalCase(idField.name) : entityName + 'Id') : entityName + 'Id';
%>
<% if (idField && idField.type === 'Custom') { %>
use <%= rootPackage %>\<%= contextPackage %>\<%= boundedContext %>\<%= aggregate %>\Domain\ValueObjects\<%= toPascalCase(idField.name) %>;
<% } else { %>
use <%= rootPackage %>\<%= contextPackage %>\<%= boundedContext %>\<%= aggregate %>\Domain\ValueObjects\<%= entityName %>Id;
<% } %>

interface <%= repositoryInterface %>
{
    public function getById(<%= idType %> $id): <%= entityName %>;

    public function store(<%= entityName %> $<%= toCamelCase(entityName) %>): void;
}

<%
function toPascalCase(str) {
    return str.split(/[\s_-]+/).map(w => w.charAt(0).toUpperCase() + w.slice(1).toLowerCase()).join('');
}

function toCamelCase(str) {
    return str.charAt(0).toLowerCase() + str.slice(1);
}
%>

