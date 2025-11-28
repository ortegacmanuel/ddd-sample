<?php

declare(strict_types=1);

namespace <%= rootPackage %>\<%= contextPackage %>\<%= boundedContext %>\<%= aggregate %>\Infrastructure\Persistence;

use <%= rootPackage %>\<%= contextPackage %>\<%= boundedContext %>\<%= aggregate %>\Domain\Entities\<%= entityName %>;
use <%= rootPackage %>\<%= contextPackage %>\<%= boundedContext %>\<%= aggregate %>\Domain\Repositories\<%= repositoryInterface %>;
<% const idField = fields.find(f => f.idAttribute); %>
<% if (idField && idField.type === 'Custom') { %>
use <%= rootPackage %>\<%= contextPackage %>\<%= boundedContext %>\<%= aggregate %>\Domain\ValueObjects\<%= toPascalCase(idField.name) %>;
<% } else { %>
use <%= rootPackage %>\<%= contextPackage %>\<%= boundedContext %>\<%= aggregate %>\Domain\ValueObjects\<%= entityName %>Id;
<% } %>
use <%= rootPackage %>\<%= contextPackage %>\Shared\Framework\Infrastructure\Persistence\EloquentRepository;
use RuntimeException;

final class <%= repositoryName %> extends EloquentRepository implements <%= repositoryInterface %>
{
    public function __construct(
        private readonly <%= mapperName %> $mapper
    ) {
    }

<% const idType = idField ? (idField.type === 'Custom' ? toPascalCase(idField.name) : entityName + 'Id') : entityName + 'Id'; %>
    public function getById(<%= idType %> $id): <%= entityName %>
    {
        /** @var <%= modelName %>|null $model */
        $model = $this->getBaseQuery()
<% if (idField && idField.type === 'Custom' && idField.subfields) { %>
<% idField.subfields.forEach(function(subfield, index) { -%>
            ->where('<%= toSnakeCase(subfield.name) %>', $id-><%= subfield.name %><%- index === 0 ? '->value' : '' %>)
<% }); -%>
<% } else { %>
            ->where('<%= idField ? toSnakeCase(idField.name) : 'id' %>', $id->value())
<% } %>
            ->first();

        if (!$model) {
            throw new RuntimeException(sprintf('<%= entityName %> with id %s not found', $id->value()));
        }

        return $this->mapper->hydrate($model);
    }

    public function store(<%= entityName %> $<%= toCamelCase(entityName) %>): void
    {
        $data = $this->mapper->extract($<%= toCamelCase(entityName) %>);

        $this->upsert($<%= toCamelCase(entityName) %>, <%= modelName %>::class, $data);
    }

    protected function getBaseQuery(): mixed
    {
        return <%= modelName %>::query();
    }
}

<%
function toPascalCase(str) {
    return str.split(/[\s_-]+/).map(w => w.charAt(0).toUpperCase() + w.slice(1).toLowerCase()).join('');
}

function toCamelCase(str) {
    return str.charAt(0).toLowerCase() + str.slice(1);
}

function toSnakeCase(str) {
    return str.replace(/([A-Z])/g, '_$1').toLowerCase().replace(/^_/, '');
}
%>

