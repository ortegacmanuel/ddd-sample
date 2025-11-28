<?php

declare(strict_types=1);

namespace CoverManager\Core\Restaurant\Application\Commands\Archive;

use CoverManager\Core\Restaurant\Domain\ValueObjects\RestaurantId;
use CoverManager\Core\Shared\Framework\Application\Commands\CommandInterface;

/**
 * @see ArchiveRestaurantCommandHandler
 */
final readonly class ArchiveRestaurantCommand implements CommandInterface
{
    public function __construct(
        public RestaurantId $restaurantId
    ) {
    }
}
