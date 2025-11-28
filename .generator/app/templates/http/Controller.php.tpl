<?php

declare(strict_types=1);

namespace <%= application.replace(/\//g, "\\") %>\<%= boundedContext %>;

use <%= application.replace(/\//g, "\\") %>\<%= boundedContext %>\<%= verbFolder %>\<%= actionName %>;
use <%= application.replace(/\//g, "\\") %>\<%= boundedContext %>\<%= verbFolder %>\<%= requestName %>;
use Illuminate\Http\JsonResponse;

final readonly class <%= controllerName %>
{
    public function <%= methodName %>(<%= requestName %> $request, <%= actionName %> $action): JsonResponse
    {
        $result = $action($request);
        return response()->json($result, <%= isCreate ? '201' : '200' %>);
    }
}

