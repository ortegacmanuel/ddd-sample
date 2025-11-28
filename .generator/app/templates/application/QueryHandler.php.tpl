<?php

declare(strict_types=1);

namespace <%= rootPackage %>\<%= contextPackage %>\<%= boundedContext %>\<%= aggregate %>\Application\Queries\<%= toPascalCase(queryName) %>;

use <%= rootPackage %>\<%= contextPackage %>\<%= boundedContext %>\<%= aggregate %>\Domain\ReadModels\<%= readModelName %>;
use <%= rootPackage %>\<%= contextPackage %>\Shared\Framework\Infrastructure\Bus\QueryBus\QueryHandlerInterface;

final readonly class <%= queryHandler %> implements QueryHandlerInterface
{
    public function __construct(
        // TODO: Inject read model repository or projection query service
    ) {
    }

<% if (isListElement) { %>
    /**
     * @return <%= readModelName %>[]
     */
    public function __invoke(<%= queryName %> $query): array
    {
        // TODO: Implement list query logic
        return [];
    }
<% } else { %>
    public function __invoke(<%= queryName %> $query): ?<%= readModelName %>
    {
        // TODO: Implement single item query logic
        return null;
    }
<% } %>
}

<%
function toPascalCase(str) {
    return str.split(/[\s_-]+/).map(w => w.charAt(0).toUpperCase() + w.slice(1).toLowerCase()).join('');
}
%>

