<?php

namespace Tests\Feature\Src\Core\Restaurant\Application\Commands\Create;

use CoverManager\App\Domain\Enums\AppEnum;
use CoverManager\Core\Restaurant\Application\Commands\Create\CreateRestaurantCommand;
use CoverManager\Core\Restaurant\Domain\ValueObjects\AppRestaurantId;
use CoverManager\Core\Restaurant\Domain\ValueObjects\RestaurantId;
use CoverManager\Core\Restaurant\Domain\Repositories\RestaurantRepositoryInterface;
use CoverManager\Shared\Framework\Helpers\Container;
use CoverManager\Shared\Framework\Infrastructure\Bus\CommandBus\CommandBusInterface;
use Faker\Factory;
use Illuminate\Foundation\Testing\TestCase;
use Illuminate\Support\Str;

class CreateRestaurantHandlerTest extends TestCase
{
    public function testCreateRestaurantHandler(): void
    {
        $faker = Factory::create();
        $commandBus = Container::getObjectInstance(CommandBusInterface::class);
        $createRestaurantCommand = new CreateRestaurantCommand(
            id: RestaurantId::random(),
            appRestaurantId: new AppRestaurantId(AppEnum::coverManager, Str::ulid()),
            name: $faker->name,
        );
        $commandBus->dispatch($createRestaurantCommand);
       
        //$this->assertDatabaseHas('crm_restaurants', ['id' => $createRestaurantCommand->id->value()]);

        $restauranRepository = Container::getObjectInstance(RestaurantRepositoryInterface::class);
        $restaurant=$restauranRepository->getById($createRestaurantCommand->id);

        $this->assertEquals($createRestaurantCommand->name, "$restaurant->name");
        $this->assertEquals($createRestaurantCommand->appRestaurantId, $restaurant->appRestaurantId);
    }
}
