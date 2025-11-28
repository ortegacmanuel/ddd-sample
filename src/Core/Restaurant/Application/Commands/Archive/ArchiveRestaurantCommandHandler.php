<?php

declare(strict_types=1);

namespace CoverManager\Core\Restaurant\Application\Commands\Archive;

use CoverManager\Core\Restaurant\Domain\Repositories\RestaurantRepositoryInterface;
use CoverManager\Core\Shared\Framework\Infrastructure\Bus\CommandBus\CommandHandlerInterface;
use CoverManager\Core\Shared\Framework\Infrastructure\Bus\EventBus\EventBusInterface;

final readonly class ArchiveRestaurantCommandHandler implements CommandHandlerInterface
{
    public function __construct(
        private RestaurantRepositoryInterface $repository,
        private EventBusInterface $eventBus
    ) {
    }

    public function __invoke(ArchiveRestaurantCommand $command): void
    {
        // TODO: Implement command handling logic
    }
}

