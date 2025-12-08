class OrdersController < ApplicationController
  before_action :require_login
  before_action :set_order, only: %i[show update admin_update cancel]
  before_action :require_admin, only: %i[admin_update]

  def index
    @orders = admin_user? ? filtered_orders : current_user.orders
  end

  def show; end

  def new
    @order = Order.find_by(id: params[:id])
  end

  def create
    cart = current_user.cart || current_user.create_cart
    total_price = cart.cart_items.includes(:product).sum { |item| item.product.price.to_d * item.quantity }
    @order = Order.create(user: current_user, total_price: total_price, status: "pending")
    cart.cart_items.update_all(cart_id: nil, order_id: @order.id)

    if @order.persisted?
      redirect_to new_order_path(id: @order.id), notice: "Order was successfully created."
    else
      redirect_to cart_path(cart), alert: "Could not create order."
    end
  end

  def update
    if @order.update(status: "placed")
      redirect_to order_path(@order), notice: "Order was successfully updated."
    else
      render :show, status: :unprocessable_entity
    end
  end

  # Admin: update status
  def admin_update
    if @order.update(order_params)
      redirect_to order_path(@order), notice: "Order updated."
    else
      redirect_to order_path(@order), alert: "Could not update order."
    end
  end

  # Admin or owner: cancel order (if not completed/cancelled)
  def cancel
    unless can_cancel_order?(admin: true)
      redirect_to order_path(@order), alert: "You cannot cancel this order."
      return
    end

    if @order.update(status: "cancelled")
      redirect_to order_path(@order), notice: "Order cancelled."
    else
      redirect_to order_path(@order), alert: "Could not cancel order."
    end
  end

  private

  def set_order
    @order = Order.find(params[:id])
  end

  def order_params
    params.require(:order).permit(:user_id, :total_price, :status)
  end

  def filtered_orders
    scope = Order.all
    if params[:status].present?
      scope = scope.where(status: params[:status])
    end
    if params[:sort].present?
      case params[:sort]
      when "date_desc"
        scope = scope.order(created_at: :desc)
      when "date_asc"
        scope = scope.order(created_at: :asc)
      when "total_desc"
        scope = scope.order(total_price: :desc)
      when "total_asc"
        scope = scope.order(total_price: :asc)
      end
    else
      scope = scope.order(created_at: :desc)
    end
    scope
  end

  def can_cancel_order?(admin: false)
    return false if @order.status == "completed" || @order.status == "cancelled"
    return admin_user? if admin
    admin_user? || @order.user == current_user
  end
end
