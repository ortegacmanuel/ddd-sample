<?php

declare(strict_types=1);

namespace <%= rootPackage %>\<%= contextPackage %>\<%= boundedContext %>\<%= aggregate %>\Infrastructure\Persistence;

use Illuminate\Database\Eloquent\Model;

/**
<% fields.forEach(function(field) { -%>
<% if (field.type === 'Custom' && field.subfields) { %>
<% field.subfields.forEach(function(subfield) { -%>
 * @property <%= phpType(subfield.type) %> $<%= toSnakeCase(field.name) %>_<%= toSnakeCase(subfield.name) %>
<% }); -%>
<% } else { %>
 * @property <%= phpType(field.type) %> $<%= toSnakeCase(field.name) %>
<% } %>
<% }); -%>
 * @property int $created_at
 * @property int $updated_at
 */
final class <%= modelName %> extends Model
{
    protected $table = '<%= tableName %>';

<% const idField = fields.find(f => f.idAttribute); %>
    protected $primaryKey = '<%= idField ? toSnakeCase(idField.name) : 'id' %>';

    public $incrementing = false;

    protected $keyType = 'string';

    protected $fillable = [
<% fields.forEach(function(field, index) { -%>
<% if (field.type === 'Custom' && field.subfields) { %>
<% field.subfields.forEach(function(subfield, subIndex) { -%>
        '<%= toSnakeCase(field.name) %>_<%= toSnakeCase(subfield.name) %>',
<% }); -%>
<% } else { %>
        '<%= toSnakeCase(field.name) %>',
<% } %>
<% }); -%>
    ];
}

<%
function phpType(type) {
    if (!type) return 'mixed';
    const t = type.toLowerCase();
    if (t === 'string' || t === 'uuid') return 'string';
    if (t === 'int' || t === 'integer' || t === 'long') return 'int';
    if (t === 'double' || t === 'float') return 'float';
    if (t === 'bool' || t === 'boolean') return 'bool';
    return 'mixed';
}

function toSnakeCase(str) {
    return str.replace(/([A-Z])/g, '_$1').toLowerCase().replace(/^_/, '');
}
%>

