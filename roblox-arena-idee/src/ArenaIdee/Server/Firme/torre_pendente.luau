-- TORRE PENDENTE (stella D, colpo dal cielo): accanto a te la torre sale dal terreno gia' storta e
-- scricchiola ("CRIIIC..."). Si gira verso il nemico e pende sempre di piu', oscillando avanti e
-- indietro: tutti trattengono il respiro ("OH NO...") mentre una fila di cerchi a terra segna dove
-- cadra'. Poi crolla come un albero tagliato: "TUMP!" lungo tutta la sua altezza. E subito dopo, come
-- niente fosse, si rialza dritta con un "DING!" tutto fiero e sprofonda di nuovo nel terreno.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CREAM = Color3.fromRGB(240, 230, 205)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 5.6
			rec.expires = G.now() + 5.6
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[1] or CREAM)
			local L = math.clamp(16 * (item.size or 1), 12, 24)
			dir = dir or S.dir(u)
			local side = Vector3.new(-dir.Z, 0, dir.X)
			local base = S.ground(G.pos(u) + dir * 2 + side * 3)
			local tower = S.model(item, { height = L })
			rec.model = tower
			local fdir = dir
			local lean, sink = math.rad(5), L
			local function put()
				if tower.Parent then
					S.place(tower, S.face(base, fdir) * CFrame.Angles(-lean, 0, 0) * CFrame.new(0, -sink, 0))
				end
			end
			put()
			S.fx("uproot", { pos = base, r = 4 })
			S.say(base + UP * 4, "CRIIIC...", c, 1)
			S.seq({
				{ 0.25, function()
					local e = S.enemy(u, 40)
					if e then
						fdir = G.flatDir(base, G.pos(e))
					end
					S.anim(0.75, function(a)
						sink = L * (1 - S.ease.out(a))
						put()
					end)
				end },
				{ 1.0, function()
					if not (S.alive(rec) and tower.Parent) then
						return
					end
					S.show("bubble", u, { tx = "OH NO...", c = c, dur = 1.2 })
					-- fila di cerchi lungo la caduta
					for i = 1, 4 do
						S.warn(S.ground(base + fdir * (L * i / 4.5)), 3.5, 1.55, c)
					end
					S.anim(1.2, function(a)
						lean = math.rad(5 + 20 * a + math.sin(a * 18) * 6 * a)
						put()
					end)
				end },
				{ 2.2, function()
					if not (S.alive(rec) and tower.Parent) then
						return
					end
					local l0 = lean
					S.anim(0.35, function(a)
						lean = l0 + (math.rad(86) - l0) * a * a
						put()
					end, function()
						if not (u.alive and S.alive(rec)) then
							return
						end
						local tip = base + fdir * L
						S.show("label", base + fdir * (L * 0.6) + UP * 4, { tx = "TUMP!", c = c, size = 1.4 })
						S.fx("quake", { pos = base + fdir * (L * 0.5), r = L * 0.6 })
						S.show("smoke", base + fdir * (L * 0.5), { c = Color3.fromRGB(180, 160, 130), n = 10, r = L * 0.4 })
						S.line(u, base + UP, tip + UP, 3.5, 14 * k, { knock = 45, up = 20, stun = 0.6, fx = item.fx, bag = rec })
					end)
				end },
				{ 3.1, function()
					if not tower.Parent then
						return
					end
					local l0 = lean
					S.anim(0.8, function(a)
						lean = l0 * (1 - S.ease.elastic(a))
						put()
					end, function()
						S.show("label", base + UP * (L + 2), { tx = "DING!", c = Color3.fromRGB(255, 230, 90) })
						S.show("sparkle", base + UP * L, { c = c, n = 10 })
					end)
				end },
				{ 4.6, function()
					S.anim(0.8, function(a)
						sink = L * a
						put()
					end, function()
						S.remove(tower)
					end)
				end },
			})
		end,
		onEnd = function(rec)
			if rec.model then
				S.remove(rec.model, 0.6)
			end
		end,
	}
end
