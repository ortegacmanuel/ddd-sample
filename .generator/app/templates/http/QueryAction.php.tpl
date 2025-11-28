<?php

declare(strict_types=1);

namespace <%= application.replace(/\//g, "\\") %>\<%= boundedContext %>\<%= aggregate %>\<%= toPascalCase(queryName) %>;

use <%= rootPackage %>\<%= contextPackage %>\<%= boundedContext %>\<%= aggregate %>\Application\Queries\<%= toPascalCase(queryName) %>\<%= queryName %>;
use <%= rootPackage %>\<%= contextPackage %>\Shared\Framework\Infrastructure\Bus\QueryBus\QueryBusInterface;
use Illuminate\Http\JsonResponse;

final readonly class <%= actionName %>
{
    public function __construct(
        private QueryBusInterface $queryBus
    ) {
    }

    public function __invoke(<%= requestName %> $request): JsonResponse
    {
<% if (!isListElement) { %>
        $dto = $request->getDto();

        $result = $this->queryBus->query(new <%= queryName %>(
            <%= fields.find(f => f.idAttribute).name %>: $dto-><%= fields.find(f => f.idAttribute).name %>
        ));

        return response()->json($result ? $result->toArray() : null);
<% } else { %>
        $results = $this->queryBus->query(new <%= queryName %>());

        return response()->json(array_map(fn($item) => $item->toArray(), $results));
<% } %>
    }
}

<%
function toPascalCase(str) {
    return str.split(/[\s_-]+/).map(w => w.charAt(0).toUpperCase() + w.slice(1).toLowerCase()).join('');
}
%>

