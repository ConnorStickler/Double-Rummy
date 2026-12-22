# Double Rummy illustration rulebase — Joker master

Status: animated suit-cycle prototype; visual review on the tablet is still required.

## Visual identity
- Preserve the original hand-painted, watercolour plate character.
- Warm ivory paper; muted sage, slate, ochre, umber and restrained terracotta.
- Faceless / minimally featured storybook characters. No glossy gradients, plastic vector finish, or generic emoji styling.
- Keep the irregular ink contour and pigment wash. Clean the drawing without sterilising it.

## Occlusion is mandatory
1. Compose every illustration back-to-front in explicit depth order.
2. A foreground object must completely conceal the fill, wash, and ink contour of anything behind it.
3. For overlapping forms, paint an opaque base silhouette first; apply the watercolour wash and its visible contour on top.
4. Do not rely on translucent wash alone to hide rear outlines.
5. Add interior lines only when they belong to the visible foreground surface.
6. No construction lines, hidden edges, stray contour fragments, or accidental line crossings may remain visible.

## Joker master design
- Preserve the approved proportions and abstract, faceless storybook expression. Use the ochre three-point jester's hat with the dark spot in its crown and the translucent sage cloak; do not flatten the watercolor washes into solid fills.
- Replace the old diamond ornaments with the four card-suit emblems. With card animation enabled, hearts, diamonds, spades and clubs cycle in that order, about 1.5 seconds per suit, using a gentle crossfade. The animation is decorative only and must never affect game state.
- With card animation disabled or reduced motion enabled, show a static, balanced four-suit emblem.
- Maintain the original card's calm, slightly antique illustration language; avoid exaggerated clown makeup, sharp horror features, or cartoon exaggeration.
- Depth order: halo/ground -> rear tunic -> front tunic panel -> suit emblems -> collar/ruff -> jester hat/head -> face shadow/spot -> visible bells/highlights -> foreground details.
- Every new layer must mask all rear contours that pass beneath it.
- Keep ornament count low and readable at playing-card size.

## Production checks
- Inspect at full card size and at actual on-screen hand size.
- Check silhouette, overlap edges, suit/rank legibility, and contrast on ivory stock.
- Check static artwork and reduced-motion rendering; card art must not depend on animation.
- Do not propagate the Joker design mechanically to court cards. Reuse the occlusion and finish rules, but give each character its own silhouette and details.

## Approval gate
The Joker is a style reference candidate, not final-approved artwork until visually reviewed. After approval, promote these rules to the shared court-card art specification.
