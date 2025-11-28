<?php

declare(strict_types=1);

namespace <%= rootPackage %>\<%= contextPackage %>\<%= boundedContext %>\<%= aggregate %>\Application\Projections;

<% events.forEach(function(event) { %>
use <%= rootPackage %>\<%= contextPackage %>\<%= boundedContext %>\<%= aggregate %>\Domain\Events\<%= event.name %>;
<% }); %>
use <%= rootPackage %>\<%= contextPackage %>\Shared\Framework\Application\Projections\ProjectionInterface;

final readonly class <%= projectionName %> implements ProjectionInterface
{
    public function __construct(
        // TODO: Inject projection storage (e.g., OpenSearch, DB)
    ) {
    }

<% events.forEach(function(event) { %>
    public function on<%= event.name %>(<%= event.name %> $event): void
    {
        // TODO: Project <%= event.title %> to read model
    }

<% }); %>
}

