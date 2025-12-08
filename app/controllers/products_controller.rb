class ProductsController < ApplicationController
  before_action :set_product, only: %i[show edit update destroy]
  before_action :require_admin, except: %i[index show search]
  before_action :set_pagination, only: %i[index search]

  def index
    load_products(Product.all)
  end

  def show; end

  def new
    @product = Product.new
  end

  def edit; end

  def create
    @product = Product.new(product_params)
    if @product.save
      redirect_to @product, notice: "Product was successfully created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    if @product.update(product_params)
      redirect_to @product, notice: "Product was successfully updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @product.destroy
    redirect_to products_path, status: :see_other, notice: "Product was successfully destroyed."
  end

  def search
    scope =
      if params[:query].present?
        query = params[:query].downcase
        name_desc_scope = Product.where("LOWER(name) LIKE ? OR LOWER(description) LIKE ?", "%#{query}%", "%#{query}%")

        price_value = Float(params[:query]) rescue nil
        price_scope = price_value ? Product.where(price: price_value) : Product.none

        name_desc_scope.or(price_scope)
      else
        Product.all
      end

    if params[:min_price].present?
      scope = scope.where("price >= ?", params[:min_price].to_d)
    end

    if params[:max_price].present?
      scope = scope.where("price <= ?", params[:max_price].to_d)
    end

    load_products(scope)
    render :index
  end

  private

  def set_product
    @product = Product.find(params[:id])
  end

  def product_params
    params.require(:product).permit(:name, :description, :image, :price)
  end

  def set_pagination
    @per_page = 8
    @page = params[:page].to_i
    @page = 1 if @page < 1
  end

  def load_products(scope)
    @total_count = scope.count
    @total_pages = [(@total_count.to_f / @per_page).ceil, 1].max

    if @page > @total_pages && @total_count.positive?
      @page = @total_pages
    end

    offset = (@page - 1) * @per_page
    @products = scope.offset(offset).limit(@per_page)
  end
end
