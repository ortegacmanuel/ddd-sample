<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Run the migrations.
     */
    public function up(): void
    {
        Schema::create('<%= tableName %>', static function (Blueprint $table) {
<% fields.forEach(function(field) { -%>
<% if (field.type === 'Custom' && field.subfields) { %>
<% field.subfields.forEach(function(subfield, subIndex) { -%>
            <%- getColumnDefinition(subfield, toSnakeCase(field.name) + '_' + toSnakeCase(subfield.name), field.idAttribute && subIndex === 0) %>;
<% }); -%>
<% } else { %>
            <%- getColumnDefinition(field, toSnakeCase(field.name), field.idAttribute) %>;
<% } %>
<% }); -%>
            $table->timestamp('created_at', 0)->default(DB::raw('CURRENT_TIMESTAMP'));
            $table->timestamp('updated_at', 0)->default(DB::raw('CURRENT_TIMESTAMP'));
        });

<% if (fields.some(f => f.type === 'Custom' && f.subfields && f.subfields.length > 1)) { %>
        Schema::table('<%= tableName %>', static function (Blueprint $table) {
<% fields.filter(f => f.type === 'Custom' && f.subfields && f.subfields.length > 1).forEach(function(field) { -%>
            $table->index([<%= field.subfields.map(sf => "'" + toSnakeCase(field.name) + '_' + toSnakeCase(sf.name) + "'").join(', ') %>]);
<% }); -%>
        });
<% } %>
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('<%= tableName %>');
    }
};

<%
function toSnakeCase(str) {
    return str.replace(/([A-Z])/g, '_$1').toLowerCase().replace(/^_/, '');
}

function getColumnDefinition(field, columnName, isPrimary) {
    const type = field.type ? field.type.toLowerCase() : 'string';
    
    let def = '$table->';
    
    if (type === 'int' || type === 'integer') {
        def += `integer('${columnName}')`;
    } else if (type === 'long' || type === 'bigint') {
        def += `bigInteger('${columnName}')`;
    } else if (type === 'double' || type === 'float') {
        def += `float('${columnName}')`;
    } else if (type === 'boolean' || type === 'bool') {
        def += `boolean('${columnName}')`;
    } else if (type === 'date') {
        def += `date('${columnName}')`;
    } else if (type === 'datetime') {
        def += `dateTime('${columnName}')`;
    } else if (type === 'uuid') {
        def += `string('${columnName}')`;
    } else {
        def += `string('${columnName}')`;
    }
    
    if (isPrimary) {
        def += '->primary()';
    }
    
    return def;
}
%>

