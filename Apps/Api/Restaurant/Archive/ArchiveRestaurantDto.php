<?php

declare(strict_types=1);

namespace Apps\Api\Restaurant\Archive;



final readonly class ArchiveRestaurantDto
{
    public function __construct(
        public string $restaurantId
    ) {
    }
}



