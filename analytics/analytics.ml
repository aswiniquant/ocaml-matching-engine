open Lob_book
open Types
open Book

type execution_preview = {
  requested_qty : int;
  fillable_qty : int;
  notional : float;
  vwap : float option;
  worst_price : price option;
}

let cumulative_bid_depth (b : book) (max_ticks_below_best : int) : int =
  if max_ticks_below_best < 0 then 0
  else
    match best_bid b with
    | None -> 0
    | Some top_p ->
        let floor_p = top_p - max_ticks_below_best in
        List.fold_left
          (fun acc (lvl : price_level) ->
            if lvl.level_price >= floor_p && lvl.level_price <= top_p then
              acc + lvl.total_qty
            else acc)
          0 (bid_levels b)

let cumulative_ask_depth (b : book) (max_ticks_above_best : int) : int =
  if max_ticks_above_best < 0 then 0
  else
    match best_ask b with
    | None -> 0
    | Some top_p ->
        let ceiling_p = top_p + max_ticks_above_best in
        List.fold_left
          (fun acc (lvl : price_level) ->
            if lvl.level_price >= top_p && lvl.level_price <= ceiling_p then
              acc + lvl.total_qty
            else acc)
          0 (ask_levels b)

let can_match_buy_at (limit_price : price option) (ask_price : price) : bool =
  match limit_price with
  | None -> true
  | Some lp -> ask_price <= lp

let can_match_sell_at (limit_price : price option) (bid_price : price) : bool =
  match limit_price with
  | None -> true
  | Some lp -> bid_price >= lp

let preview_buy_execution (b : book) (limit_price : price option)
    (target_qty : int) : execution_preview =
  let rec walk rem_qty notional filled worst = function
    | [] -> (filled, notional, worst)
    | _ when rem_qty <= 0 -> (filled, notional, worst)
    | (lvl : price_level) :: rest ->
        if not (can_match_buy_at limit_price lvl.level_price) then
          (filled, notional, worst)
        else
          let take = min rem_qty lvl.total_qty in
          let next_notional =
            notional +. (float_of_int (take * lvl.level_price))
          in
          walk (rem_qty - take) next_notional (filled + take)
            (Some lvl.level_price) rest
  in
  if target_qty <= 0 then
    {
      requested_qty = target_qty;
      fillable_qty = 0;
      notional = 0.0;
      vwap = None;
      worst_price = None;
    }
  else
    let filled, notional, worst = walk target_qty 0.0 0 None (ask_levels b) in
    let vwap =
      if filled > 0 then Some (notional /. float_of_int filled) else None
    in
    {
      requested_qty = target_qty;
      fillable_qty = filled;
      notional;
      vwap;
      worst_price = worst;
    }

let preview_sell_execution (b : book) (limit_price : price option)
    (target_qty : int) : execution_preview =
  let rec walk rem_qty notional filled worst = function
    | [] -> (filled, notional, worst)
    | _ when rem_qty <= 0 -> (filled, notional, worst)
    | (lvl : price_level) :: rest ->
        if not (can_match_sell_at limit_price lvl.level_price) then
          (filled, notional, worst)
        else
          let take = min rem_qty lvl.total_qty in
          let next_notional =
            notional +. (float_of_int (take * lvl.level_price))
          in
          walk (rem_qty - take) next_notional (filled + take)
            (Some lvl.level_price) rest
  in
  if target_qty <= 0 then
    {
      requested_qty = target_qty;
      fillable_qty = 0;
      notional = 0.0;
      vwap = None;
      worst_price = None;
    }
  else
    let filled, notional, worst = walk target_qty 0.0 0 None (bid_levels b) in
    let vwap =
      if filled > 0 then Some (notional /. float_of_int filled) else None
    in
    {
      requested_qty = target_qty;
      fillable_qty = filled;
      notional;
      vwap;
      worst_price = worst;
    }

let slippage_bps ~(side : side) ~(arrival_mid : float) ~(exec_vwap : float) :
    float option =
  if arrival_mid <= 0.0 then None
  else
    let signed_diff =
      match side with
      | Buy -> exec_vwap -. arrival_mid
      | Sell -> arrival_mid -. exec_vwap
    in
    Some (10_000.0 *. signed_diff /. arrival_mid)

let total_traded_volume (trades : trade list) : int =
  List.fold_left (fun acc (t : trade) -> acc + t.qty) 0 trades

let trade_vwap (trades : trade list) : float option =
  let total_qty, total_notional =
    List.fold_left
      (fun (q_acc, n_acc) (t : trade) ->
        (q_acc + t.qty, n_acc +. (float_of_int (t.qty * t.price))))
      (0, 0.0) trades
  in
  if total_qty <= 0 then None
  else Some (total_notional /. float_of_int total_qty)
