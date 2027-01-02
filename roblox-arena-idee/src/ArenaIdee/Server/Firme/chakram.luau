-- CHAKRAM (stella H, throw): i lanci che rimbalzano e tornano restano. Al primo lancio e poi ogni quarto il
-- disco atterra di taglio accanto al nemico e gli corre attorno come una rotella da pasticcere: "ZIIING!",
-- per terra resta un solco di scintille che disegna un cerchio. Quando il cerchio si chiude, il tondo di
-- prato ritagliato salta su come un coperchio, "TAC!", e catapulta in aria chi ci sta sopra. Poi il disco
-- ti torna in mano.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 200, 60)
	local GRASS = Color3.fromRGB(90, 170, 70)

	local function cutter(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		local P = e and S.ground(G.pos(e)) or S.aim(u, ps.aim, 24)
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or GOLD)
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.5 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local R = 4.5
		local disc = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 2.8, 2.8), color = c, mat = "Metal", life = 2.8 })
		local hole = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 1.2, 1.2), color = Color3.fromRGB(40, 35, 30), life = 2.8 })
		local function put(pos, tangent, roll)
			local cf = CFrame.lookAt(pos, pos + tangent) * CFrame.Angles(roll, 0, 0)
			disc.CFrame = cf
			hole.CFrame = cf
		end
		-- volo fino al bordo del cerchio
		local start = P - d * R + UP * 1.5
		local from = G.pos(u) + UP * 1
		S.warn(P, R, 1.1, c)
		S.say(u.model, "TAGLIA!", c, 0.6)
		local groove, said = 0, false
		S.loop(function(dt, t)
			if not disc.Parent then
				return false
			end
			if t < 0.3 then
				put(from:Lerp(start, t / 0.3), d, t * 40)
				return true
			end
			-- giro attorno al nemico: lascia il solco
			local a = math.min(1, (t - 0.3) / 0.8)
			local th = -math.pi / 2 + a * math.pi * 2
			local radial = side * math.cos(th) + d * math.sin(th)
			local tangent = -side * math.sin(th) + d * math.cos(th)
			local pos = P + radial * R + UP * 1.4
			put(pos, tangent, t * 40)
			local want = math.floor(a * 12)
			while groove < want do
				groove = groove + 1
				local ga = -math.pi / 2 + (groove / 12) * math.pi * 2
				local gp = P + (side * math.cos(ga) + d * math.sin(ga)) * R + UP * 0.08
				S.part({ size = Vector3.new(0.5, 0.12, 2.5), cf = S.face(gp, -side * math.sin(ga) + d * math.cos(ga)), color = c, neon = true, life = 1.6 - a * 0.6 })
			end
			if not said then
				said = true
				S.show("label", P + UP * 5, { tx = "ZIIING!", c = c, size = 0.9 })
			end
			return a < 1
		end, 1.3)
		-- il cerchio si chiude: il tondo di prato salta su
		S.seq({ { 1.15, function()
			if not u.alive then
				return
			end
			local lid = S.part({ shape = "Cylinder", size = Vector3.new(0.8, R * 2, R * 2), color = GRASS, mat = "Grass", life = 1.4 })
			S.anim(0.6, function(a)
				local h = 3 * math.sin(a * math.pi)
				lid.CFrame = CFrame.new(P + UP * (0.3 + h)) * CFrame.Angles(0.5 * math.sin(a * math.pi), 0, math.pi / 2)
			end, function()
				S.fade(lid, 0.4)
			end)
			S.show("label", P + UP * 7, { tx = "TAC!", c = GOLD, size = 1.2 })
			S.fx("uproot", { pos = P, r = R })
			S.hit(u, P, R + 0.3, 12 * k, { knock = 6, up = 40, fx = item.fx, bag = w })
			-- il disco torna in mano
			local p0 = disc.Position
			S.anim(0.4, function(a)
				if disc.Parent and u.alive and u.root then
					put(p0:Lerp(u.root.Position + UP, a), d, a * 20)
				end
			end, function()
				S.remove(disc)
				S.remove(hole)
				S.fx("poof", { c = c, pos = G.pos(u), r = 1.5 })
			end)
		end } })
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			cutter(ps, item, w)
		end,
	}
end
