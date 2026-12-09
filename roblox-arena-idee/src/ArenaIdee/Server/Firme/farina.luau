-- FARINA (stella J, bomb): il sacco di farina fa la CORSA NEI SACCHI! Salta verso il nemico, "HOP! HOP!
-- HOP!", e a ogni salto sbuffa un po' di farina. Arrivato si gonfia tutto mentre a terra si accende il
-- cerchio, "ETC... ETC...", e poi "ETCIUUU!": starnutisce una nuvola bianca enorme. Chi c'e' dentro
-- resta tutto infarinato, non vede piu' niente e gira a vuoto confuso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(250, 250, 245)
	local BEIGE = Color3.fromRGB(220, 200, 160)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 5
			rec.expires = G.now() + 5
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local sz = math.clamp(item.size or 1, 0.8, 1.4)
			local cW = item.colors[1] or WHITE
			local cB = item.colors[2] or BEIGE
			local c = G.fxColor(item.fx, cB)
			local R = math.clamp(((item.p and item.p.radius) or 13) * 0.6, 6, 10) * sz
			local sack = S.model(item, { height = 3 * sz })
			S.remove(sack, 4.5)
			local pos = S.ground(G.pos(u) + S.dir(u) * 4)
			S.place(sack, CFrame.new(pos))
			S.say(sack, "PRONTI... VIA!", cB, 0.8)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive and sack.Parent) then
					return
				end
				local e = S.enemy(u, 50)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(pos, P)
				if d.Magnitude < 0.1 then
					d = S.dir(u)
				end
				local land = S.ground(P - d * 1.5)
				local hops = {}
				for i = 1, 3 do
					hops[i] = pos:Lerp(land, i / 3)
				end
				local function hop(i)
					if not (S.alive(rec) and sack.Parent) then
						return
					end
					local a0 = (i == 1) and pos or hops[i - 1]
					S.fly(sack, a0, hops[i], 0.32, 3.5, function()
						S.show("label", hops[i] + UP * 4, { tx = "HOP!", c = cB, size = 0.7 + i * 0.1 })
						S.fx("poof", { c = cW, pos = hops[i] + UP * 0.5, r = 1.5 })
						if i < 3 then
							hop(i + 1)
						end
					end)
				end
				hop(1)
				-- si gonfia e starnutisce
				S.seq({
					{ 1.0, function()
						if not (S.alive(rec) and sack.Parent) then
							return
						end
						S.warn(land, R, 1, c)
						S.say(sack, "ETC... ETC...", cB, 0.9)
						S.grow(sack, 1, 1.5, 0.9)
						S.show("meter", land + UP * 7, { tx = "STARNUTO", c = cW, dur = 0.9 })
					end },
					{ 2.0, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", land + UP * 8, { tx = "ETCIUUU!", c = cW, size = 1.4 })
						S.fx("cloud", { c = cW, pos = land + UP * 2, r = R, time = 2 })
						S.fx("poof", { c = cW, pos = land + UP * 2, r = R })
						S.shake(land, 0.6)
						local _, list = S.hit(u, land, R, 10 * k, { knock = 26, up = 8, fx = item.fx, bag = rec })
						for i = 1, #list do
							local t = list[i].u
							S.status(t, "confuse", 1.8, 1, u)
							S.show("tint", t, { c = cW, dur = 2 })
						end
						if sack.Parent then
							S.fade(sack, 0.3)
						end
					end },
					{ 2.6, function()
						S.show("smoke", land + UP * 3, { c = cW, n = 8, r = R * 0.7 })
					end },
				})
			end, "farina")
		end,
	}
end
