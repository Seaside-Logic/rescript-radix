open Vitest
open Browser

let s = React.string

let getStyle: string => string = %raw(`s => document.querySelector(s).getAttribute("style") ?? ""`)
let focusedId: unit => string = %raw(`() => document.activeElement?.id ?? ""`)

/** Props that show up in the DOM or in focus, rather than through a callback. */
describe("props reach Radix", () => {
  it("OneTimePasswordField.Input: autoFocus", () => {
    mount(
      <OneTimePasswordField.Root>
        <OneTimePasswordField.Input id="first" autoFocus=true />
        <OneTimePasswordField.Input />
      </OneTimePasswordField.Root>,
    )
    expect(focusedId())->toEqual("first")
  })

  it("Slider.Range: origin", () => {
    mount(
      <Slider.Root min={-100.} max=100. defaultValue=[50.]>
        <Slider.Track> <Slider.Range origin=0. className="range" /> </Slider.Track>
        <Slider.Thumb />
      </Slider.Root>,
    )
    expect(getStyle(".range"))->toContain("left: 50%")
    expect(getStyle(".range"))->toContain("right: 25%")
  })

  it("Portal.Provider: container", () => {
    let container = createElement("section")
    mount(<Portal.Provider container> <Portal.Root> {s("inside")} </Portal.Root> </Portal.Provider>)
    let text: Dom.element => string = %raw(`e => e.textContent`)
    expect(text(container))->toEqual("inside")
  })

  // happy-dom has no native Tab movement, so check for the focus sentinel Radix adds when Tab may leave the popover.
  it("Popover.Content: loopFocus", () => {
    let hasSentinel = loopFocus =>
      Render.toString(
        <Popover.Root defaultOpen=true> <Popover.Content loopFocus> {s("content")} </Popover.Content> </Popover.Root>,
      )->String.includes(`data-radix-popover-focus-sentinel="before"`)
    expect(hasSentinel(true))->toEqual(false)
    expect(hasSentinel(false))->toEqual(true)
  })
})

/** Radix consumes these props without a visible effect here. Under a wrong name they would land on the DOM node. */
let consumed = [
  ("Popover collisionStrategy", <Popover.Root defaultOpen=true> <Popover.Content collisionStrategy=#shift> {s("content")} </Popover.Content> </Popover.Root>),
  ("Tooltip collisionStrategy", <Tooltip.Provider> <Tooltip.Root defaultOpen=true> <Tooltip.Content collisionStrategy=#shift> {s("content")} </Tooltip.Content> </Tooltip.Root> </Tooltip.Provider>),
  ("HoverCard collisionStrategy", <HoverCard.Root defaultOpen=true> <HoverCard.Content collisionStrategy=#shift> {s("content")} </HoverCard.Content> </HoverCard.Root>),
  ("DropdownMenu collisionStrategy", <DropdownMenu.Root defaultOpen=true> <DropdownMenu.Content collisionStrategy=#shift> {s("content")} </DropdownMenu.Content> </DropdownMenu.Root>),
  ("Slider thumbAlignment", <Slider.Root defaultValue=[0.] thumbAlignment=#center> <Slider.Track> {s("content")} </Slider.Track> </Slider.Root>),
]

describe("props are not passed on to the DOM", () => {
  consumed->Array.forEach(((name, element)) =>
    it(name, () => {
      let html = Render.toString(element)
      expect(html)->toContain("content")
      expect(html->String.includes("collisionStrategy") || html->String.includes("thumbAlignment"))->toEqual(false)
    })
  )
})
