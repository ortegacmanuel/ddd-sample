<?php

declare(strict_types=1);

namespace Apps\Api\Restaurant;

use Apps\Api\Restaurant\Archive\ArchiveRestaurantAction;
use Apps\Api\Restaurant\Archive\ArchiveRestaurantRequest;
use Illuminate\Http\JsonResponse;

final readonly class RestaurantController
{
    public function archive(ArchiveRestaurantRequest $request, ArchiveRestaurantAction $action): JsonResponse
    {
        $result = $action($request);
        return response()->json($result, 200);
    }
}

