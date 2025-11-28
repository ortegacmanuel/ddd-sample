<?php

declare(strict_types=1);

namespace <%= rootPackage %>\<%= contextPackage %>\<%= boundedContext %>\Application\Commands\<%= verbFolder %>;

use <%= rootPackage %>\<%= contextPackage %>\<%= boundedContext %>\Domain\Repositories\<%= repositoryInterface %>;
use <%= rootPackage %>\<%= contextPackage %>\Shared\Framework\Infrastructure\Bus\CommandBus\CommandHandlerInterface;
use <%= rootPackage %>\<%= contextPackage %>\Shared\Framework\Infrastructure\Bus\EventBus\EventBusInterface;

final readonly class <%= commandHandler %> implements CommandHandlerInterface
{
    public function __construct(
        private <%= repositoryInterface %> $repository,
        private EventBusInterface $eventBus
    ) {
    }

    public function __invoke(<%= commandName %> $command): void
    {
        // TODO: Implement command handling logic
    }
}

