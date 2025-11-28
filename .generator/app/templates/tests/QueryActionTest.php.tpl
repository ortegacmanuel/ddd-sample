<?php

declare(strict_types=1);

namespace Tests\Feature\<%= application.replace(/\//g, "\\") %>\<%= boundedContext %>;

use <%= application.replace(/\//g, "\\") %>\<%= boundedContext %>\<%= verbFolder %>\<%= actionName %>;
use <%= rootPackage %>\<%= contextPackage %>\<%= boundedContext %>\Domain\ValueObjects\<%= entityName %>Id;
use Faker\Factory;
use Tests\Unit\CoverTestCase;

/**
 * Tests for the <%= actionName %>
 */
class <%= actionName %>Test extends CoverTestCase
{
    protected function setUp(): void
    {
        parent::setUp();
    }

    public function test<%= toPascalCase(queryName) %>Action(): void
    {
        // Arrange
        $faker = Factory::create();
        
        // TODO: Create test data first using CommandBus
        
        /** @var <%= actionName %> $action */
        $action = app(<%= actionName %>::class);

        // Act
        // TODO: Create proper request DTO
        // $result = $action($requestDto);

        // Assert
        // TODO: Add assertions
        $this->markTestIncomplete('Query action test needs implementation');
    }
}

<%
function toPascalCase(str) {
    return str.split(/[\s_-]+/).map(w => w.charAt(0).toUpperCase() + w.slice(1).toLowerCase()).join('');
}
%>
