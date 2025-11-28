<?php

declare(strict_types=1);

namespace Apps\Api\Restaurant\Archive;

use CoverManager\Core\Restaurant\Application\Commands\Archive\ArchiveRestaurantCommand;
use CoverManager\Core\Restaurant\Domain\ValueObjects\RestaurantId;
use CoverManager\Core\Shared\Framework\Infrastructure\Bus\CommandBus\CommandBusInterface;
use Illuminate\Http\JsonResponse;

final readonly class ArchiveRestaurantAction
{
    public function __construct(
        private CommandBusInterface $commandBus
    ) {
    }

    public function __invoke(ArchiveRestaurantRequest $request): JsonResponse
    {
        $dto = $request->getDto();

        $this->commandBus->dispatch(new ArchiveRestaurantCommand(
            restaurantId: new RestaurantId($dto->restaurantId)
        ));

        return response()->json([
            'message' => 'Archive Restaurant executed successfully'
        ], 200);
    }
}



