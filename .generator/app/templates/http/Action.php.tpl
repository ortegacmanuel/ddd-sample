<?php

declare(strict_types=1);

namespace <%= application.replace(/\//g, "\\") %>\<%= boundedContext %>\<%= verbFolder %>;

use <%= rootPackage %>\<%= contextPackage %>\<%= boundedContext %>\Application\Commands\<%= verbFolder %>\<%= commandName %>;
use <%= rootPackage %>\<%= contextPackage %>\Shared\Framework\Infrastructure\Bus\CommandBus\CommandBusInterface;
use <%= application.replace(/\//g, "\\") %>\<%= boundedContext %>\<%= verbFolder %>\<%= requestName %>;
use Illuminate\Http\JsonResponse;

final readonly class <%= actionName %>
{
    public function __construct(
        private CommandBusInterface $commandBus
    ) {
    }

    public function __invoke(<%= requestName %> $request): JsonResponse
    {
        $dto = $request->getDto();

        $this->commandBus->dispatch(new <%= commandName %>(
<% fields.forEach(function(field, index) { -%>
            <%= field.name %>: $dto-><%= field.name %><%= index < fields.length - 1 ? ',' : '' %>
<% }); -%>
        ));

        return response()->json([
            'message' => '<%= commandTitle %> executed successfully'
        ], <% if (isCreate) { %>201<% } else { %>200<% } %>);
    }
}

<%
function toPascalCase(str) {
    return str.split(/[\s_-]+/).map(w => w.charAt(0).toUpperCase() + w.slice(1).toLowerCase()).join('');
}
%>

