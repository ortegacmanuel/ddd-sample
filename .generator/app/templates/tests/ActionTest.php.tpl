<?php

declare(strict_types=1);

namespace Tests\Feature\<%= application.replace(/\//g, "\\") %>\<%= boundedContext %>;

use <%= application.replace(/\//g, "\\") %>\<%= boundedContext %>\<%= verbFolder %>\<%= actionName %>;
use <%= application.replace(/\//g, "\\") %>\<%= boundedContext %>\<%= verbFolder %>\<%= toPascalCase(commandTitle) %>Dto;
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

    public function test<%= toPascalCase(commandTitle) %>Action(): void
    {
        // TODO: Implement test<%= toPascalCase(commandTitle) %>Action logic
        // Test that triggering HTTP resquest dispatches the command
    }
}

<%
function toPascalCase(str) {
    return str.split(/[\s_-]+/).map(w => w.charAt(0).toUpperCase() + w.slice(1).toLowerCase()).join('');
}

function toSnakeCase(str) {
    return str.replace(/([A-Z])/g, '_$1').toLowerCase().replace(/^_/, '');
}

function getFakerValue(type, fieldName) {
    if (!type) return '$faker->word';
    const t = type.toLowerCase();
    const name = (fieldName || '').toLowerCase();
    
    if (name.includes('id') && (t === 'uuid' || t === 'ulid' || t === 'string')) {
        return '\\Illuminate\\Support\\Str::ulid()';
    }
    if (name.includes('name')) return '$faker->name';
    if (name.includes('email')) return '$faker->email';
    if (name.includes('phone')) return '$faker->phoneNumber';
    
    if (t === 'string') return '$faker->word';
    if (t === 'int' || t === 'integer' || t === 'long') return '$faker->randomNumber()';
    if (t === 'double' || t === 'float') return '$faker->randomFloat(2)';
    if (t === 'bool' || t === 'boolean') return '$faker->boolean';
    if (t === 'uuid' || t === 'ulid') return '\\Illuminate\\Support\\Str::ulid()';
    if (t === 'custom') {
        // For custom value objects, assume they have a constructor or factory
        return 'new ' + toPascalCase(fieldName) + '(/* TODO: add params */)';
    }
    
    return '$faker->word';
}

function getAssertValue(field) {
    const name = (field.name || '').toLowerCase();
    
    // For ID fields with value objects
    if (name.includes('id') && field.type && field.type.toLowerCase() !== 'string') {
        return '$dto->' + field.name + '->value()';
    }
    
    // For simple types
    return '$dto->' + field.name;
}
%>
