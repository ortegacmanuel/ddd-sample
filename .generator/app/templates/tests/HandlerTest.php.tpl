<?php

namespace Tests\Feature\Src\<%= contextPackage %>\<%= boundedContext %>\Application\Commands\<%= verbFolder %>;

use <%= rootPackage %>\<%= contextPackage %>\<%= boundedContext %>\Application\Commands\<%= verbFolder %>\<%= commandName %>;
use <%= rootPackage %>\<%= contextPackage %>\<%= boundedContext %>\Domain\Repositories\<%= repositoryInterface %>;
use <%= rootPackage %>\<%= contextPackage %>\<%= boundedContext %>\Domain\ValueObjects\<%= entityName %>Id;
<% if (valueObjects.length > 0) { %>
<% valueObjects.forEach(function(vo) { %>
use <%= rootPackage %>\<%= contextPackage %>\<%= boundedContext %>\Domain\ValueObjects\<%= vo.name %>;
<% }); %>
<% } %>
use <%= rootPackage %>\Shared\Framework\Helpers\Container;
use <%= rootPackage %>\Shared\Framework\Infrastructure\Bus\CommandBus\CommandBusInterface;
use Faker\Factory;
use Illuminate\Foundation\Testing\TestCase;
use Illuminate\Support\Str;

class <%= commandHandler %>Test extends TestCase
{
    public function test<%= commandHandler %>(): void
    {
        // TODO: Implement test<%= commandHandler %> logic
        // Test that the command handling logic and also that new state is saved to the database
    }
}

<%
function getFakerValue(type, fieldName) {
    if (!type) return '$faker->word';
    const t = type.toLowerCase();
    const name = (fieldName || '').toLowerCase();
    
    if (name.includes('id') && (t === 'uuid' || t === 'ulid' || t === 'string')) {
        const idClass = fieldName.charAt(0).toUpperCase() + fieldName.slice(1);
        return idClass + '::random()';
    }
    if (name.includes('name')) return '$faker->name';
    if (name.includes('email')) return '$faker->email';
    if (name.includes('phone')) return '$faker->phoneNumber';
    
    if (t === 'string') return '$faker->word';
    if (t === 'int' || t === 'integer' || t === 'long') return '$faker->randomNumber()';
    if (t === 'double' || t === 'float') return '$faker->randomFloat(2)';
    if (t === 'bool' || t === 'boolean') return '$faker->boolean';
    if (t === 'uuid' || t === 'ulid') return 'Str::ulid()';
    if (t === 'custom') {
        // For custom value objects
        return 'new ' + fieldName.charAt(0).toUpperCase() + fieldName.slice(1) + '(/* TODO: add params */)';
    }
    
    return '$faker->word';
}
%>

