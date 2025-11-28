<?php

declare(strict_types=1);

namespace CoverManager\Core\Restaurant\Restaurant\Domain\Events;

use CoverManager\Core\Restaurant\Restaurant\Domain\Entities\Restaurant;
use CoverManager\Core\Shared\Framework\Domain\Events\DomainEvent;
use CoverManager\Core\Shared\Framework\Helpers\MixedHelper;

final class RestaurantArchivedEvent extends DomainEvent
{
    public const string NAME = 'covermanager.restaurant.restaurant_archived_event';

    public static function fromEntity(Restaurant $restaurant): self
    {
        return new self(MixedHelper::getString($restaurant->id->getValue()));
    }

    public function getName(): string
    {
        return self::NAME;
    }
}



