-- WATER (stella B): sotto il nemico compare un gorgo azzurro che fa "GLU GLU", poi un water salta
-- fuori dal terreno e apre la tavoletta: "FLUSH!", lo risucchia in un vortice e lo risputa lontano,
-- tutto gocciolante. Poi il coperchio della cassetta salta via e una fontana bagna chi e' intorno.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local AQUA = Color3.fromRGB(80, 190, 255)
	local CERAMIC = Color3.fromRGB(245, 248, 252)
	local FOAM = Color3.fromRGB(220, 245, 255)

	local function run(rec, spot, dir)
		local u = S.owner(rec)
		local item = rec.item
		local k = S.mul(item)
		local sz = math.clamp(item.size or 1, 0.7, 2)
		local H = 3.2 * sz
		local R = math.clamp(4 * math.sqrt(sz), 3.5, 7)
		local c = G.fxColor(item.fx, AQUA)
		rec.bits = {}
		S.say(u.model, "TIRO LO SCIACQUONE!", AQUA, 1)

		local P, loo, lid, face
		local victims = {}
		S.seq({
			-- 1) il gorgo sotto il nemico (avviso)
			{ 0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 40)
				P = e and S.ground(G.pos(e)) or S.ground(G.pos(u) + dir * 14)
				face = G.flatDir(P, G.pos(u))
				S.warn(P, R, 0.8, c)
				S.show("ring", P, { c = c, r = R, dur = 0.8 })
				S.show("glyphs", P, { tx = "o", c = FOAM, mode = "rise", dur = 0.8 })
				S.say(P + UP * 2, "GLU GLU...", AQUA, 0.8)
				-- il gorgo insegue il nemico ancora un attimo, poi si ferma (0,6 s prima)
				G.after(0.2, function()
					if S.alive(rec) and e and e.alive then
						local now = S.ground(G.pos(e))
						if (now - P).Magnitude > 1 and (now - P).Magnitude < 10 then
							P = now
							face = G.flatDir(P, G.pos(u))
							S.warn(P, R, 0.6, c)
							S.show("ring", P, { c = c, r = R, dur = 0.6 })
						end
					end
				end, "water gorgo")
			end },
			-- 2) il water salta fuori e risucchia
			{ 1.0, function()
				if not (S.alive(rec) and P) then
					return
				end
				loo = S.model(item, { height = H })
				rec.model = loo
				local cf = S.face(P, face)
				S.place(loo, cf * CFrame.new(0, -H, 0))
				S.anim(0.25, function(a)
					if loo.Parent then
						S.place(loo, cf * CFrame.new(0, -H * (1 - S.ease.back(a)), 0))
					end
				end)
				lid = S.lid(loo, {
					size = Vector3.new(H * 0.5, 0.15, H * 0.55),
					pos = Vector3.new(0, H * 0.48, -H * 0.12),
					hinge = Vector3.new(0, 0, H * 0.27),
					color = item.colors[1] or CERAMIC,
				})
				lid:open(0.3, 105)
				S.fx("uproot", { pos = P, r = R })
				S.fx("vortex", { pos = P + UP, r = R, c = c, time = 1.4 })
				S.show("label", P + UP * (H + 2), { tx = "FLUSH!", c = AQUA })
				local _, list = S.hit(u, P + UP, R, 4 * k, { fx = item.fx, knock = 0, bag = rec })
				for i = 1, #list do
					local t = list[i].u
					victims[#victims + 1] = t
					S.status(t, "stun", 1.4, 1, u)
					S.show("glyphs", t, { tx = "@", c = AQUA, mode = "spin", dur = 1.4 })
					if t.model then
						S.say(t.model, "AIUTOOO!", FOAM, 1)
					end
				end
				-- giri nel vortice
				for j = 1, 3 do
					G.after(j * 0.4, function()
						if not (S.alive(rec) and loo.Parent) then
							return
						end
						for _, t in ipairs(victims) do
							if t.alive and (S.ground(G.pos(t)) - P).Magnitude < R + 3 then
								S.hitOne(u, t, 3 * k, { fx = item.fx, knock = 0, bag = rec })
							end
						end
					end, "water giro")
				end
			end },
			-- 3) lo risputa lontano, gocciolante
			{ 2.4, function()
				if not (S.alive(rec) and loo and loo.Parent) then
					return
				end
				S.fx("geyser", { pos = P, r = R, c = c })
				S.shake(P, 1.2)
				for _, t in ipairs(victims) do
					if t.alive and (S.ground(G.pos(t)) - P).Magnitude < R + 4 then
						local away = G.flatDir(P, G.pos(t))
						if (G.pos(t) - P).Magnitude < 1 then
							away = -face
						end
						S.hitOne(u, t, 8 * k, { fx = item.fx, knock = 0, bag = rec })
						G.knock(t, UP * 70 + away * 45)
						S.show("glyphs", t, { tx = "~", c = AQUA, mode = "rain", dur = 2.5 })
						if t.model then
							S.say(t.model, "PLIC... PLOC...", AQUA, 1.2)
						end
					end
				end
				S.say(loo, "BURP!", CERAMIC, 0.7)
			end },
			-- 4) il coperchio della cassetta salta e la fontana bagna intorno
			{ 2.9, function()
				if not (S.alive(rec) and loo and loo.Parent) then
					return
				end
				S.say(loo, "BLUB!", AQUA, 0.6)
				local top = S.cf(loo) * CFrame.new(0, H * 0.95, H * 0.3)
				local cap = S.part({ size = Vector3.new(H * 0.55, 0.25, H * 0.25), cf = top, color = item.colors[1] or CERAMIC, life = 2 })
				rec.bits[#rec.bits + 1] = cap
				S.fly(cap, top.Position, top.Position + UP * 0.1 - face * 3, 1.0, 9, function()
					S.fade(cap, 0.3)
				end, 2)
				S.warn(P, R + 3, 0.6, c)
				S.show("ring", P, { c = FOAM, r = R + 3, dur = 0.6 })
			end },
			{ 3.5, function()
				if not (S.alive(rec) and loo and loo.Parent) then
					return
				end
				S.fx("geyser", { pos = P + UP * H, r = R + 3, c = FOAM })
				S.show("props", P + UP * H, { c = AQUA, c2 = FOAM, mode = "ball", n = 10 })
				S.hit(u, P + UP, R + 3, 5 * k, { fx = item.fx, knock = 30, slow = 2, bag = rec })
			end },
			-- 5) chiude la tavoletta e sprofonda
			{ 4.3, function()
				if not (loo and loo.Parent) then
					return
				end
				if lid then
					lid:close(0.2)
				end
				S.say(loo, "BLUB BLUB!", AQUA, 0.8)
				local cf = S.cf(loo)
				S.anim(0.8, function(a)
					if loo.Parent then
						S.place(loo, cf * CFrame.new(0, -H * a * a, 0))
					end
				end, function()
					if loo.Parent then
						loo:Destroy()
					end
				end)
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 5.8
			rec.expires = G.now() + 5.8
			local u = S.owner(rec)
			dir = dir and Vector3.new(dir.X, 0, dir.Z) or S.dir(u)
			if dir.Magnitude < 0.01 then
				dir = S.dir(u)
			end
			run(rec, spot or S.front(u, 8), dir.Unit)
		end,
		onEnd = function(rec)
			for _, p in ipairs(rec.bits or {}) do
				S.remove(p)
			end
			if rec.model and rec.model.Parent then
				S.fade(rec.model, 0.3)
			end
		end,
	}
end
