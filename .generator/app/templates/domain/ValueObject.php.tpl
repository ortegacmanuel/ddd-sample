<?php

declare(strict_types=1);

namespace <%= rootPackage %>\<%= contextPackage %>\<%= boundedContext %>\<%= aggregate %>\Domain\ValueObjects;

<% if (valueObject.name.endsWith('Id')) { %>
use <%= rootPackage %>\<%= contextPackage %>\Shared\Framework\Domain\ValueObjects\Ulid;

final class <%= valueObject.name %> extends Ulid
{
}
<% } else { %>
use <%= rootPackage %>\<%= contextPackage %>\Shared\Framework\Domain\ValueObjects\ValueObject;
use <%= rootPackage %>\<%= contextPackage %>\Shared\Framework\Domain\ValueObjects\JsonPersistenceInterface;

final readonly class <%= valueObject.name %> extends ValueObject implements JsonPersistenceInterface
{
    public function __construct(
<% valueObject.fields.forEach(function(field, index) { -%>
        public <%- phpType(field.type) %> $<%= field.name %><%= index < valueObject.fields.length - 1 ? ',' : '' %>
<% }); -%>
    ) {
    }

    public static function fromArray(array $data): self
    {
        return new self(
<% valueObject.fields.forEach(function(field, index) { -%>
            <%= field.name %>: $data['<%= field.name %>']<%= index < valueObject.fields.length - 1 ? ',' : '' %>
<% }); -%>
        );
    }

    public function toArray(): array
    {
        return [
<% valueObject.fields.forEach(function(field, index) { -%>
            '<%= field.name %>' => $this-><%= field.name %><%= index < valueObject.fields.length - 1 ? ',' : '' %>
<% }); -%>
        ];
    }

    public function jsonSerialize(): array
    {
        return $this->toArray();
    }

    public static function fromJson(string $json): self
    {
        return self::fromArray(json_decode($json, true));
    }

    public function toJson(): string
    {
        return json_encode($this->toArray());
    }
}
<% } %>

<%
function phpType(type) {
    if (!type) return 'mixed';
    const t = type.toLowerCase();
    if (t === 'string') return 'string';
    if (t === 'int' || t === 'integer' || t === 'long') return 'int';
    if (t === 'double' || t === 'float') return 'float';
    if (t === 'bool' || t === 'boolean') return 'bool';
    return 'string';
}
%>

