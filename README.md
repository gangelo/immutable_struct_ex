[![Ruby](https://github.com/gangelo/immutable_struct_ex/actions/workflows/ruby.yml/badge.svg)](https://github.com/gangelo/immutable_struct_ex/actions/workflows/ruby.yml)
[![Gem Version](https://badge.fury.io/rb/immutable_struct_ex.svg)](https://badge.fury.io/rb/immutable_struct_ex)
[![Documentation](https://img.shields.io/badge/docs-rdoc.info-blue.svg)](https://www.rubydoc.info/gems/immutable_struct_ex/)
[![License](https://img.shields.io/badge/license-MIT-yellowgreen.svg)](#license)

# immutable_struct_ex

Create and initialize a Struct in one step, with field assignment disabled and
value-based `==` comparison against Hash and Struct objects.

## Intended use

Use this gem for a small number of configuration, settings, or options objects
that are constructed during application startup or component setup and then read
throughout the application. It is also useful for occasional context objects and
test fixtures that benefit from named fields and custom helper methods.

The intended tradeoff is infrequent construction in exchange for a concise,
one-call API. Choose the scale from your application's measurements rather than
a fixed object-count limit.

### Configuration example

Create the configuration once and reuse it:

```ruby
require 'immutable_struct_ex'

module ExampleApp
  SETTINGS = ImmutableStructEx.new(
    timeout_seconds: 5,
    retry_limit: 2,
    enabled_features: %i[search exports].freeze
  ) do
    def retries_enabled?
      retry_limit.positive?
    end
  end
end

ExampleApp::SETTINGS.timeout_seconds # => 5
ExampleApp::SETTINGS.retries_enabled? # => true
ExampleApp::SETTINGS.enabled_features # => [:search, :exports]
ExampleApp::SETTINGS.retry_limit = 3 # raises NoMethodError
```

Parse and validate incoming configuration values before constructing the object.
Environment loading, defaults, coercion, and schema validation remain application
responsibilities. Writer protection prevents accidental field reassignment;
mutable values and nested values need their own freezing when required. The
example freezes its flat feature list, whose elements are Symbols.

## Performance tradeoffs

Each `ImmutableStructEx.new` call creates a fresh anonymous Ruby `Struct` class,
initializes an instance, and applies writer protection. That convenience adds
class and method setup work and allocations compared with constructing another
instance of a class you have already defined. The implementation uses `Struct`.

For configuration built once at startup, that setup cost is paid once per
configuration object. Reuse the resulting object rather than reconstructing it
on each access.

For large collections of records with the same fields, or frequent construction
in request handling, event processing, and row-processing loops, define a reusable
[Struct](https://docs.ruby-lang.org/en/4.0/Struct.html) or
[Data](https://docs.ruby-lang.org/en/4.0/Data.html) class once and instantiate it as
needed. Choose the class whose mutation and extension behavior fits your API.

Measure construction time, allocations, garbage collection, and access patterns
in the actual workload when performance matters. Small construction benchmarks
illustrate this tradeoff; they do not establish an application-wide performance
guarantee. Field count, custom block behavior, Ruby version, and runtime settings
all affect the result.

## Compatibility

Version 2.0 supports CRuby 3.3, 3.4, and 4.0. Local development uses Ruby 4.0.10;
CI tests the latest patch of each supported series on Linux, macOS, and Windows.
Upgrade Ruby before moving from 1.x to 2.0. The gem has no runtime dependencies.

## Installation

Add `gem 'immutable_struct_ex', '~> 2.0'` to your Gemfile and run `bundle install`,
or run `gem install immutable_struct_ex`.

## Usage

```ruby
require 'immutable_struct_ex'

person = ImmutableStructEx.new(first: 'John', last: 'Doe', phone: '(201) 555-0100')
person.first    # => 'John'
person[:last]  # => 'Doe'
person.to_h    # => { first: 'John', last: 'Doe', phone: '(201) 555-0100' }
```

String keys are supported and become Symbol member names, as with Ruby Struct:

```ruby
person = ImmutableStructEx.new(**{ 'first' => 'John', 'last' => 'Doe' })
person.members # => [:first, :last]
person.first   # => 'John'
```

An empty call returns an empty record. Member names follow Ruby Struct method
lookup; avoid names such as `to_h` or `initialize` that replace core record behavior.

### Writer protection and copies

Named assignment and indexed assignment raise `NoMethodError`:

```ruby
person.first = 'Jane'   # raises NoMethodError
person[:first] = 'Jane' # raises NoMethodError
```

Both `dup` and `clone` retain writer protection, methods defined by the factory
block, and comparison behavior. Copying remains shallow. Extensions added to an
individual object follow normal Ruby `dup`/`clone` rules for singleton methods.

Field values retain their original references. Mutable strings, arrays, hashes,
and nested objects can still change through those references:

```ruby
names = ['John']
record = ImmutableStructEx.new(names: names)
names << 'Jane'
record.names # => ['John', 'Jane']
```

Records remain extensible after construction, including for dependent gems that
add methods with `extend`. Ruby reflection and explicitly invoking private
initialization can bypass writer protection. Freeze caller-owned values yourself
when your application requires them to remain unchanged.

### Comparison

```ruby
record = ImmutableStructEx.new(name: 'John')
record == { name: 'John' }            # => true
record == Struct.new(:name).new('John') # => true
record.dup == { name: 'John' }        # => true
record == { name: 'Jane' }           # => false
record == nil                       # => false
```

`==` compares the objects' `to_h` results, including custom `to_h` methods. Ruby's
Struct rules for `eql?` and `hash` remain in effect; cross-type `==` equality does
not make different record classes interchangeable as Hash keys.

### Blocks and initialization

The optional block runs in the generated Struct class. Custom initializers can
use field writers while constructing the original record; writer protection is
applied after initialization completes.

```ruby
person = ImmutableStructEx.new(first: 'John', last: 'Doe') do
  def full_name
    "#{first} #{last}"
  end
end
person.full_name # => 'John Doe'
```

### Custom formatting

This example redacts formatted output and `to_h`. The original field readers
continue to return their original values.

```ruby
user = ImmutableStructEx.new(username: 'demo', password: 'example-secret', ssn: '000-00-0000') do
  def to_h
    super.merge(password: '[REDACTED]', ssn: '[REDACTED]')
  end

  def inspect
    to_h.inspect
  end

  alias_method :to_s, :inspect
end
user.to_h # => { username: 'demo', password: '[REDACTED]', ssn: '[REDACTED]' }
user.inspect.include?('[REDACTED]') # => true
```

## Development

1. **Set up Ruby and dependencies.**
   - Select the Ruby version in `.ruby-version` and run `bin/setup`.
   - Expect Bundler to install the development and test dependencies.
2. **Run quality checks.**
   - Run `bundle exec rake`, `bundle exec reek lib`, and `bundle exec bundle-audit check --update`.
   - Expect the specs, lint, code-smell analysis, and dependency audit to pass.
3. **Check documentation and examples.**
   - Run `bundle exec yard doc --no-output --no-save` and exercise affected examples.
   - Expect valid API documentation and the documented behavior.
4. **Build and inspect the package.**
   - Run `gem build immutable_struct_ex.gemspec`, then `ruby script/check_package.rb immutable_struct_ex-VERSION.gem`, replacing `VERSION` with the library version.
   - Expect only library files, README, changelog, license, and code of conduct in the archive.

Use `bin/console` for an interactive prompt. CI runs the Ruby/platform matrix and
the documentation, advisory, code-smell, and package checks.

## Releasing

1. **Prepare a reviewed release.**
   - Update the library version, changelog, compatibility information, and examples on a feature branch; run the quality checks.
   - Obtain the maintainer's explicit approval to merge and require green destination CI.
2. **Inspect the release package.**
   - Build from the reviewed release commit, check its contents, and test an isolated installation.
   - Expect the version, supported Ruby range, and public API to match the reviewed release.
3. **Publish and tag with approval.**
   - Obtain explicit publication approval, create and push an annotated `vVERSION` tag at the reviewed commit, and publish the inspected archive with `gem push immutable_struct_ex-VERSION.gem`.
   - Verify the tag's commit and the published version, checksum, and installation.
4. **Record the release.**
   - Record the release date, commit SHA, tag, and verified package checksum in the changelog through a reviewed documentation update.
   - Clean up the completed feature branch and return the local checkout to `main` after verifying the merge and green CI.

## Contributing

Bug reports and pull requests are welcome at
[gangelo/immutable_struct_ex](https://github.com/gangelo/immutable_struct_ex).
Follow the [code of conduct](CODE_OF_CONDUCT.md).

## License

Released under the [MIT License](LICENSE.txt).
