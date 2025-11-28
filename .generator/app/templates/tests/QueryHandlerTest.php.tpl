<?php

namespace Tests\Feature\Src\<%= contextPackage %>\<%= boundedContext %>\Application\Queries\<%= verbFolder %>;

use <%= rootPackage %>\<%= contextPackage %>\<%= boundedContext %>\Application\Queries\<%= verbFolder %>\<%= queryName %>;
use <%= rootPackage %>\<%= contextPackage %>\<%= boundedContext %>\Domain\ValueObjects\<%= entityName %>Id;
use <%= rootPackage %>\Shared\Framework\Helpers\Container;
use <%= rootPackage %>\Shared\Framework\Infrastructure\Bus\QueryBus\QueryBusInterface;
use Faker\Factory;
use Illuminate\Foundation\Testing\TestCase;

class <%= queryHandler %>Test extends TestCase
{
    public function test<%= queryHandler %>(): void
    {
        // Arrange
        $faker = Factory::create();
        $queryBus = Container::getObjectInstance(QueryBusInterface::class);
        
        // TODO: Create test data first using CommandBus
        
        $query = new <%= queryName %>(
            // TODO: Add query parameters
        );

        // Act
        $result = $queryBus->query($query);

        // Assert
        $this->assertNotNull($result);
        // TODO: Add more specific assertions
    }
}

