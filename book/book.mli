open Types

type price_level = {
  level_price : price;
  total_qty : int;
  orders : order list;
}

type book

val empty_book : book
val best_bid_level : book -> price_level option
val best_ask_level : book -> price_level option
val best_bid : book -> price option
val best_ask : book -> price option
val spread : book -> int option
val mid_price : book -> float option
val top_bid_qty : book -> int
val top_ask_qty : book -> int
val book_imbalance : book -> float option
val microprice : book -> float option
val find_order : book -> order_id -> order option
val check_invariants : book -> (unit, string) result

val submit_order :
  ?verify_invariants:bool ->
  book ->
  order_request ->
  (book * trade list, book_error) result

val cancel_order :
  ?verify_invariants:bool ->
  book ->
  order_id ->
  (book, book_error) result

val modify_order :
  ?verify_invariants:bool ->
  book ->
  order_id ->
  price ->
  qty ->
  (book * trade list, book_error) result

val bid_levels : book -> price_level list
val ask_levels : book -> price_level list
