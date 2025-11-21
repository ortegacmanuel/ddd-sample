<?php

declare(strict_types=1);

namespace Tests\Feature\Apps\Api\Restaurant;

use Apps\Api\Restaurant\Create\CreateRestaurantAction;
use CoverManager\App\Domain\Enums\AppEnum;
use CoverManager\Core\Restaurant\Application\Commands\Create\CreateRestaurantCommand;
use CoverManager\Core\Restaurant\Domain\ValueObjects\RestaurantId;
use CoverManager\Core\Restaurant\Domain\ValueObjects\AppRestaurantId;
use Faker\Factory;
use Tests\Unit\CoverTestCase;

/**
 * Tests for the RestaurantClientCreatedAction
 * We will test that after the creation of a restaurant client, info is propagated from cover to the crm
 */
class RestaurantCreatedActionTest extends CoverTestCase
{

    protected function setUp(): void
    {
        parent::setUp();

    }

    public function testRestaurantCreateActionWithCoverManagerApp(): void
    {
        // arrange
        $faker = Factory::create();
        $id = RestaurantId::random();
        $appRestaurantId = new AppRestaurantId(AppEnum::coverManager, (string)$id->getValue());
        $command = new CreateRestaurantCommand(
            id: $id,
            appRestaurantId: $appRestaurantId,
            name: $faker->name,
        );
        $action = new CreateRestaurantAction($this->commandBus);

        // act
        $action($command);

        // assert
        $this->assertDatabaseHas('crm_restaurants', ['id' => $command->id->value()]);
    }
}
