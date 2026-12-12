# frozen_string_literal: true

RSpec.describe ImmutableStructEx do
  describe '.new' do
    it 'supports empty records' do
      expect(described_class.new.to_h).to eq({})
    end

    it 'accepts string keys without treating them as a Struct class name' do
      record = described_class.new(**{ 'name' => 'Ada', 'age' => 37 })

      expect(record.name).to eq('Ada')
      expect(record.to_h).to eq(name: 'Ada', age: 37)
    end

    it 'does not create a named constant for an uppercase string key' do
      record = described_class.new(**{ 'ImmutableStructExProfile' => 'Ada' })

      expect(record[:ImmutableStructExProfile]).to eq('Ada')
      expect(Struct.const_defined?(:ImmutableStructExProfile, false)).to be(false)
    end

    %i[members instance_eval extend singleton_class].each do |member|
      it "handles the #{member} field without invoking its value as a protocol method" do
        record = described_class.new(**{ member => 'value', name: 'Ada' })

        expect(record[member]).to eq('value')
        expect(record.name).to eq('Ada')
        expect { record[:name] = 'Grace' }.to raise_error(NoMethodError)
      end
    end

    it 'preserves nil and false as distinct field values' do
      expect(described_class.new(missing: nil, enabled: false).to_h).to eq(missing: nil, enabled: false)
    end

    it 'allows a custom initializer to use generated writers before protection is applied' do
      record = described_class.new(name: 'Ada') do
        def initialize(name:)
          self.name = name.upcase
        end
      end

      expect(record.name).to eq('ADA')
      expect { record.name = 'Grace' }.to raise_error(NoMethodError)
    end

    it 'retains shallow values without freezing caller-owned objects' do
      names = ['Ada']
      record = described_class.new(names: names)
      names << 'Grace'

      expect(record.names).to equal(names)
      expect(record.names).to eq(%w[Ada Grace])
    end

    it 'allows post-construction extensions used by dependent gems' do
      record = described_class.new(name: 'Ada')
      extension = Module.new do
        def label
          "Person: #{name}"
        end
      end
      record.extend(extension)

      expect(record.label).to eq('Person: Ada')
      expect(record).not_to be_frozen
    end
  end

  %i[dup clone].each do |operation|
    describe "##{operation}" do
      let(:record) { described_class.new(name: 'Ada') }
      let(:copy) { record.public_send(operation) }

      it 'preserves field values in a distinct object' do
        expect(copy).not_to equal(record)
        expect(copy.to_h).to eq(name: 'Ada')
      end

      it 'preserves protection against named and indexed assignment' do
        expect { copy.name = 'Grace' }.to raise_error(NoMethodError)
        expect { copy[:name] = 'Grace' }.to raise_error(NoMethodError)
        expect(record.name).to eq('Ada')
        expect(copy.name).to eq('Ada')
      end

      it 'preserves comparison with hashes and ordinary structs' do
        other = Struct.new(:name).new('Ada')

        expect(copy == { name: 'Ada' }).to be(true)
        expect(copy == other).to be(true)
        expect(copy == { name: 'Grace' }).to be(false)
        expect(copy == nil).to be(false)
      end

      it 'preserves custom methods defined by the factory block' do
        original = described_class.new(name: 'Ada') do
          def label
            name.upcase
          end
        end

        expect(original.public_send(operation).label).to eq('ADA')
      end
    end
  end

  it 'protects repeated duplicates, including an extend field' do
    copy = described_class.new(extend: 'value', name: 'Ada').dup.dup

    expect(copy[:extend]).to eq('value')
    expect { copy.name = 'Grace' }.to raise_error(NoMethodError)
  end

  it 'keeps direct comparison-module extension compatible' do
    record = Struct.new(:name).new('Ada')
    record.extend(described_class::Comparable)

    expect(record == { name: 'Ada' }).to be(true)
  end
end

RSpec.describe ImmutableStructEx, 'comparison extension contracts' do
  it 'compares records whose fields shadow is_a?' do
    first = described_class.new(**{ is_a?: 'value' })
    second = described_class.new(**{ is_a?: 'value' })

    expect(first == second).to be(true)
  end

  it 'uses custom to_h results when comparing originals and duplicates' do
    record = described_class.new(password: 'example-secret') do
      def to_h
        super.merge(password: '[REDACTED]')
      end
    end

    expect(record == { password: '[REDACTED]' }).to be(true)
    expect(record.dup == { password: '[REDACTED]' }).to be(true)
  end
end
