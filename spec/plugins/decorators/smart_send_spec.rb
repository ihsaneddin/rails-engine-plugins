require "spec_helper"
require "active_support/all"
require File.expand_path("../../../lib/plugins/decorators/smart_send", __dir__)
require File.expand_path("../../dummy/lib/dummy/plugins/decorators/support", __dir__)

RSpec.describe Plugins::Decorators::SmartSend do
  let(:host) { Dummy::PluginsDecoratorsSupport::SmartSendHost.new }

  it "passes positional arguments" do
    expect(host.smart_send(:positional, ["a", "b"])).to eq(["a", "b"])
  end

  it "maps keyword arguments from a trailing hash" do
    expect(host.smart_send(:keyword, [{ required: "x", optional: "y" }])).to eq(["x", "y"])
  end

  it "supports mixed positional and keyword arguments" do
    expect(host.smart_send(:mixed, ["a", "b", { flag: true, extra: 1 }])).to eq(["a", "b", true, { extra: 1 }])
  end

  it "forwards event arguments and keywords together without consuming arguments twice" do
    def host.guard(*documents, approved:, reason: nil, **options)
      [documents, approved, reason, options]
    end

    args = ["A", "B", "C", {approved: true, reviewer: 4}]
    expect(host.smart_send(:guard, args)).to eq([%w[A B C], true, nil, {reviewer: 4}])
    expect(host.smart_send(:guard, [{approved: false, reason: "pending"}])).to eq([[], false, "pending", {}])
    expect(args.last).to eq(approved: true, reviewer: 4)
  end

  it "keeps ordinary positional hashes and keyword defaults" do
    def host.collect(first, *others, approved: false)
      [first, others, approved]
    end

    expect(host.smart_send(:collect, [1, 2, {id: 3}])).to eq([1, [2, {id: 3}], false])
    expect(host.smart_send(:collect, [1, 2, {approved: true, other: 3}])).to eq([1, [2], true])
  end

  it "leaves trailing positional parameters for Ruby to bind after a splat" do
    def host.print_pages(*pages, cover, color: false)
      [pages, cover, color]
    end

    expect(host.smart_send(:print_pages, [1, 2, 3, {color: true}])).to eq([[1, 2], 3, true])
    expect(host.smart_send(:print_pages, [3])).to eq([[], 3, false])
  end
end
