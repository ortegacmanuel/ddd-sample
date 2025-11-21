<?php

declare(strict_types=1);

namespace Apps\Api\Restaurant\Create;

use Apps\Shared\Http\AbstractFormRequest;
use CoverManager\App\Domain\Enums\AppEnum;
use CoverManager\Core\Restaurant\Domain\ValueObjects\RestaurantId;
use CoverManager\Core\Restaurant\Application\Commands\Create\CreateRestaurantCommand;
use CoverManager\Core\Restaurant\Domain\ValueObjects\AppRestaurantId;
use CoverManager\Shared\Framework\Helpers\MixedHelper;

final class CreateRestaurantRequest extends AbstractFormRequest
{
    public function getCommand(): CreateRestaurantCommand
    {
        $app = AppEnum::from($this->getHelper()->getString('app'));

        return new CreateRestaurantCommand(
            id: RestaurantId::random(),
            name: MixedHelper::getString($this->getHelper()->getString('name')),
            appRestaurantId: new AppRestaurantId(app: $app, id: $this->getHelper()->getString('appRestaurantId')),
        );
    }
}
