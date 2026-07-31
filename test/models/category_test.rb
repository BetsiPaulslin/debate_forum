# test/models/category_test.rb

require "test_helper"

class CategoryTest < ActiveSupport::TestCase
  def setup
    @category = categories(:technology)
  end

  test "should be valid" do
    assert @category.valid?
  end

  test "requires name" do
    @category.name = nil
    assert_not @category.valid?
  end

  test "name should be unique" do
    duplicate = Category.new(name: @category.name, slug: "unique-slug")
    assert_not duplicate.valid?
  end

  test "slug should be unique" do
    duplicate = Category.new(name: "Unique Name", slug: @category.slug)
    assert_not duplicate.valid?
  end

  test "generates slug from name before validation" do
    category = Category.new(name: "Test Category")
    category.valid?
    assert_equal "test-category", category.slug
  end

  test "has many debates" do
    assert_respond_to @category, :debates
    assert_kind_of ActiveRecord::Associations::CollectionProxy, @category.debates
  end

  test "slug is parameterized" do
    category = Category.new(name: "Test Category With Spaces!")
    category.valid?
    assert_equal "test-category-with-spaces", category.slug
    assert_equal category.slug, category.to_param
  end
end
