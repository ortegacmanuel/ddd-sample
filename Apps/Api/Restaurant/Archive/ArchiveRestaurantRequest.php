<?php

declare(strict_types=1);

namespace Apps\Api\Restaurant\Archive;

use Apps\Shared\Http\AbstractFormRequest;

final class ArchiveRestaurantRequest extends AbstractFormRequest
{
    public function getDto(): ArchiveRestaurantDto
    {
        return new ArchiveRestaurantDto(
            restaurantId: $this->getHelper()->getString('restaurant_id')
        );
    }
}



