local ls = require('luasnip')
local s = ls.snippet
local i = ls.insert_node
local fmta = require('luasnip.extras.fmt').fmta

return {
  s(
    'fn',
    fmta(
      [[
fn <>(<>)<> {
    <>
}
]],
      { i(1, 'name'), i(2), i(3), i(0) }
    )
  ),
  s(
    'pfn',
    fmta(
      [[
pub fn <>(<>)<> {
    <>
}
]],
      { i(1, 'name'), i(2), i(3), i(0) }
    )
  ),
  s(
    'afn',
    fmta(
      [[
async fn <>(<>)<> {
    <>
}
]],
      { i(1, 'name'), i(2), i(3), i(0) }
    )
  ),
  s(
    'struct',
    fmta(
      [[
#[derive(Debug)]
struct <> {
    <>
}
]],
      { i(1, 'Name'), i(0) }
    )
  ),
  s(
    'enum',
    fmta(
      [[
#[derive(Debug)]
enum <> {
    <>
}
]],
      { i(1, 'Name'), i(0) }
    )
  ),
  s(
    'impl',
    fmta(
      [[
impl <> {
    <>
}
]],
      { i(1, 'Type'), i(0) }
    )
  ),
  s(
    'match',
    fmta(
      [[
match <> {
    <> =>> <>,
}
]],
      { i(1, 'expr'), i(2, '_'), i(0, 'todo!()') }
    )
  ),
  s(
    'test',
    fmta(
      [[
#[test]
fn <>() {
    <>
}
]],
      { i(1, 'it_works'), i(0) }
    )
  ),
  s(
    'tmod',
    fmta(
      [[
#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn <>() {
        <>
    }
}
]],
      { i(1, 'it_works'), i(0) }
    )
  ),
  s('pl', fmta('println!("<>", <>);<>', { i(1, '{}'), i(2), i(0) })),
  s('dbg', fmta('dbg!(<>);<>', { i(1), i(0) })),
}
