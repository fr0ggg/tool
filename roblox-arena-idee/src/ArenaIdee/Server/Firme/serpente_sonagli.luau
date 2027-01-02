-- SERPENTE A SONAGLI (stella G, aura): il serpente si arrotola e alza la coda: il sonaglio vibra
-- "TSS-TSS-TSS!" e manda anelli di suono color sabbia. Per terra si accende un percorso a zig-zag fino al
-- nemico: il serpente ci scivola sopra di lato, a S, lasciando le sue tracce oblique nella sabbia, e chi
-- sta sul percorso viene sferzato. Arrivato in fondo spalanca le fauci: "SSSNAP!", morso velenoso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SAND = Color3.fromRGB(225, 195, 135)
	local RATTLE = Color3.fromRGB(205, 175, 120)

	local function sidewind(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or SAND)
		S.hold(me, 2.4)
		local home = me.pos
		local P = S.ground(G.pos(t))
		local d = G.flatDir(home, P)
		me.facing = d
		local side = Vector3.new(-d.Z, 0, d.X)
		-- il sonaglio: tre anelli in cima alla coda che vibrano
		local rings = {}
		for i = 1, 3 do
			rings[i] = S.part({ shape = "Ball", size = Vector3.new(0.7 - i * 0.12, 0.5, 0.7 - i * 0.12), color = RATTLE, life = 1.2 })
		end
		S.pose(model, "Tail", CFrame.Angles(math.rad(60), 0, 0), 0.2)
		S.loop(function(dt, tt)
			if not (rings[1].Parent and me.alive) then
				return false
			end
			local base = G.pos(me) - me.facing * 1.6 + UP * 1.2
			for i = 1, 3 do
				local j = math.sin(tt * 70 + i) * 0.18
				rings[i].CFrame = CFrame.new(base + UP * (i * 0.45) + side * j)
			end
			return true
		end, 1.2)
		S.say(model, "TSS-TSS-TSS!", c, 0.9)
		S.show("ring", model, { c = c, r = 10, n = 3 })
		-- il percorso a zig-zag (l'avviso)
		local pts = { home }
		for i = 1, 4 do
			local s = (i % 2 == 1) and 3 or -3
			if i == 4 then
				s = 0
			end
			pts[#pts + 1] = S.ground(home:Lerp(P, i / 4) + side * s)
		end
		G.after(0.25, function()
			for i = 2, 4 do
				S.warn(pts[i], 2.6, 0.8, c)
			end
			S.warn(P, 4.5, 1.4, c)
		end, "sonagli avviso")
		-- la corsa di lato, a S
		G.after(1.05, function()
			if not (me.alive and model.Parent and S.alive(rec)) then
				return
			end
			S.pose(model, "Tail", CFrame.new(), 0.2)
			local seen, prev, lastSeg = {}, me.pos, 1
			S.anim(0.55, function(a)
				if not me.alive then
					return
				end
				local f = a * 4
				local seg = math.min(4, math.floor(f) + 1)
				local p = pts[seg]:Lerp(pts[seg + 1], f - (seg - 1))
				me.pos = p
				me.facing = G.flatDir(pts[seg], pts[seg + 1])
				S.sweep(me, prev + UP, p + UP, 2.2, 4 * k, { knock = 20, fx = item.fx, bag = rec }, seen)
				prev = p
				if seg ~= lastSeg then
					lastSeg = seg
					local track = S.part({ size = Vector3.new(0.6, 0.12, 3.2), color = Color3.fromRGB(150, 120, 80), life = 2.2,
						cf = S.face(pts[seg] + UP * 0.06, me.facing) * CFrame.Angles(0, math.rad(35), 0) })
					G.after(1.5, function()
						if track.Parent then
							S.fade(track, 0.6)
						end
					end, "traccia")
				end
			end, function()
				if not (me.alive and model.Parent and S.alive(rec)) then
					return
				end
				S.pose(model, "Jaw", CFrame.Angles(math.rad(-40), 0, 0), 0.12)
				S.show("label", P + UP * 6, { tx = "SSSNAP!", c = c, size = 1.3 })
				S.hit(me, P, 4.5, 10 * k, { knock = 35, stun = 0.6, slow = 1.5, fx = item.fx, bag = rec })
				S.fx("bite", { model = model, pos = P + UP * 2 })
				S.show("sparkle", P + UP * 2, { c = Color3.fromRGB(140, 220, 90), n = 10 })
				G.after(0.4, function()
					if model.Parent then
						S.pose(model, "Jaw", CFrame.new(), 0.2)
					end
				end, "fauci")
			end)
		end, "sonagli corsa")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = { every = 8, range = 30, pause = 2.4, fn = function(me, t)
				return sidewind(me, t, rec)
			end }
		end,
	}
end
