require "./spec_helper"

describe Xberg do
  it "lists supported formats (proves the FFI library loads)" do
    formats = Xberg.list_supported_formats
    formats.should_not be_nil
  end
end
