<?php

declare(strict_types=1);

namespace Apps\Api\Restaurant;

use Apps\Api\Restaurant\Create\CreateRestaurantAction;
use Apps\Api\Restaurant\Create\CreateRestaurantRequest;

final readonly class RestaurantController
{
    public function create(CreateRestaurantRequest $request, CreateRestaurantAction $action): void
    {
        $action($request->getCommand());
    }

}
