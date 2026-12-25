# frozen_string_literal: true

require "spec_helper"
require File.expand_path("../../../lib/plugins/decorators/hooks", __dir__)

RSpec.describe Plugins::Decorators::Hooks do
  let(:host) { Class.new { include Plugins::Decorators::Hooks } }

  it "runs only once for the selected class definition" do
    selected = stub_const("PluginsHooksSelectedSpec", Class.new)
    stub_const("PluginsHooksOtherSpec", Class.new)
    calls = []
    host.after_class_defined(selected) { |klass| calls << klass }

    Object.class_eval("class PluginsHooksOtherSpec; end")
    expect(calls).to be_empty
    Object.class_eval("class PluginsHooksSelectedSpec; end")
    Object.class_eval("class PluginsHooksSelectedSpec; end")
    expect(calls).to eq([selected])
  end

  it "disables the matching trace before propagating a declaration failure" do
    selected = stub_const("PluginsHooksFailureSpec", Class.new)
    calls = []
    host.after_class_defined(selected) do |klass|
      calls << klass
      raise ArgumentError, "invalid declaration"
    end

    expect { Object.class_eval("class PluginsHooksFailureSpec; end") }.to raise_error(ArgumentError, "invalid declaration")
    expect { Object.class_eval("class PluginsHooksFailureSpec; end") }.not_to raise_error
    expect(calls).to eq([selected])
  end
end
