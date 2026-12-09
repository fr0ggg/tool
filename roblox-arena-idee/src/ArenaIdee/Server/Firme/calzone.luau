-- CALZONE (stella H, bomba): lanci il calzone che atterra "SPLAT!" vicino al nemico (il cerchio rosso
-- resta acceso fino allo scoppio: e' l'avviso). Dai bordi escono fili di mozzarella bollente che si
-- attaccano a chi e' vicino e lo tengono incollato, mentre il calzone si gonfia di vapore ("FSSSS!",
-- la barra si riempie). Quando e' pieno: "SBOTTONATO!", scoppia in una fiammata di mozzarella.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CHEESE = Color3.fromRGB(255, 245, 200)
	local FIRE = Color3.fromRGB(255, 120, 40)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.5
			rec.expires = G.now() + 4.5
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local c = G.fxColor(item.fx, FIRE)
			local sz = math.clamp(item.size or 1, 0.8, 1.5)
			local R = ((item.p and item.p.radius) or 9) * sz
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 45)
				local P = S.ground(e and G.pos(e) or S.front(u, 15))
				local land = S.ground(P + G.flatDir(P, G.pos(u)) * 2)
				S.warn(P, R, 2.4, c)
				S.say(u.model, "RIPIENO BOLLENTE!", item.colors[1] or c, 0.8)
				local m = S.model(item, { height = 2 * sz })
				S.remove(m, 3)
				S.fly(m, G.pos(u) + UP * 2, land + UP, 0.5, 6, function()
					if not (S.alive(rec) and u.alive and m.Parent) then
						return
					end
					S.show("label", land + UP * 4, { tx = "SPLAT!", c = CHEESE, size = 0.9 })
					S.fx("thud", { pos = land, r = 3 })
					S.show("meter", m, { tx = "VAPORE", c = c, dur = 1.7 })
					S.grow(m, 1, 1.7, 1.7)
					-- i fili di mozzarella: fino a tre, a chi e' vicino
					local strings, targets = {}, S.targets(u.team, land, R + 3)
					for i = 1, math.min(3, #targets) do
						local t = targets[i].u
						S.status(t, "glue", 1.6, 1, u)
						strings[i] = { t = t, p = S.part({ size = Vector3.new(0.25, 0.25, 1), color = CHEESE, life = 1.8 }) }
					end
					if #strings > 0 then
						S.show("label", land + UP * 6, { tx = "FILA FILA!", c = CHEESE, size = 0.8 })
					end
					S.loop(function(dt, t)
						if not (S.alive(rec) and m.Parent) then
							return false
						end
						local from = land + UP * (1 + math.sin(t * 20) * 0.1)
						for i = 1, #strings do
							local s = strings[i]
							if s.p.Parent and s.t.alive then
								local to = G.pos(s.t)
								s.p.Size = Vector3.new(0.25, 0.25, math.max(0.3, (to - from).Magnitude))
								s.p.CFrame = CFrame.lookAt((from + to) / 2, to)
							end
						end
						if math.floor(t * 4) ~= math.floor((t - dt) * 4) then
							S.show("smoke", from + UP, { c = CHEESE, n = 2, r = 1 })
						end
						return t < 1.75
					end, 2)
					S.say(m, "FSSSS!", CHEESE, 1.4)
					G.after(1.75, function()
						for i = 1, #strings do
							S.remove(strings[i].p)
						end
						S.remove(m)
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "SBOTTONATO!", c = c, size = 1.3 })
						S.show("props", land + UP, { c = CHEESE, n = 10, mode = "ball" })
						S.boom(u, P, R, 14 * k, { bag = rec, fx = item.fx, burn = 1.5, knock = 30, up = 8, c = c })
					end, "calzone scoppio")
				end, 1)
			end, "calzone")
		end,
	}
end
