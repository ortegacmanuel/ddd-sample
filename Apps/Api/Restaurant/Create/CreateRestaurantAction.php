<?php

declare(strict_types=1);

namespace Apps\Api\Restaurant\Create;

use CoverManager\Core\Restaurant\Application\Commands\Create\CreateRestaurantCommand;
use CoverManager\Shared\Framework\Infrastructure\Bus\CommandBus\CommandBusInterface;

final readonly class CreateRestaurantAction
{
    public function __construct(private CommandBusInterface $commandBus)
    {
    }

    public function __invoke(CreateRestaurantCommand $command): void
    {
        $this->commandBus->dispatch($command);
    }
}
