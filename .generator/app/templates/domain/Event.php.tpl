<?php

declare(strict_types=1);

namespace <%= rootPackage %>\<%= contextPackage %>\<%= boundedContext %>\<%= aggregate %>\Domain\Events;

use <%= rootPackage %>\<%= contextPackage %>\<%= boundedContext %>\<%= aggregate %>\Domain\Entities\<%= entityName %>;
use <%= rootPackage %>\<%= contextPackage %>\Shared\Framework\Domain\Events\DomainEvent;
use <%= rootPackage %>\<%= contextPackage %>\Shared\Framework\Helpers\MixedHelper;

final class <%= event.name %> extends DomainEvent
{
    public const string NAME = 'covermanager.<%= toSnakeCase(boundedContext) %>.<%= toSnakeCase(event.name) %>';

    public static function fromEntity(<%= entityName %> $<%= toCamelCase(entityName) %>): self
    {
        return new self(MixedHelper::getString($<%= toCamelCase(entityName) %>->id->getValue()));
    }

    public function getName(): string
    {
        return self::NAME;
    }
}

<%
function toSnakeCase(str) {
    return str.replace(/([A-Z])/g, '_$1').toLowerCase().replace(/^_/, '');
}

function toCamelCase(str) {
    return str.charAt(0).toLowerCase() + str.slice(1);
}
%>

