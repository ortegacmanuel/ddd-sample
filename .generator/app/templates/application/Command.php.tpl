<?php

declare(strict_types=1);

namespace <%= rootPackage %>\<%= contextPackage %>\<%= boundedContext %>\Application\Commands\<%= verbFolder %>;

use <%= rootPackage %>\<%= contextPackage %>\Shared\Framework\Application\Commands\CommandInterface;

/**
 * @see <%= commandHandler %>
 */
final readonly class <%= commandName %> implements CommandInterface
{
    // TODO: Add fields to command
    public function __construct(
    ) {
    }
}
