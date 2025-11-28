<?php

namespace Tests\Feature\Src\Core\Restaurant\Application\Commands\Archive;

use CoverManager\Core\Restaurant\Application\Commands\Archive\ArchiveRestaurantCommand;
use CoverManager\Core\Restaurant\Domain\Repositories\RestaurantRepositoryInterface;
use CoverManager\Core\Restaurant\Domain\ValueObjects\RestaurantId;

use CoverManager\Shared\Framework\Helpers\Container;
use CoverManager\Shared\Framework\Infrastructure\Bus\CommandBus\CommandBusInterface;
use Faker\Factory;
use Illuminate\Foundation\Testing\TestCase;
use Illuminate\Support\Str;

class ArchiveRestaurantCommandHandlerTest extends TestCase
{
    public function testArchiveRestaurantCommandHandler(): void
    {
        // TODO: Implement testArchiveRestaurantCommandHandler logic
        // Test that the command handling logic and also that new state is saved to the database
    }
}



