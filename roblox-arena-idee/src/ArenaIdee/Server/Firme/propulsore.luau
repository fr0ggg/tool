-- PROPULSORE (stella I, move): la sparata in avanti resta. In piu' attorno al nemico si agganciano quattro
-- razzetti di manovra, come se fosse un'astronave da parcheggiare: "MANOVRA DI ATTRACCO!". I razzetti
-- sbuffano uno dopo l'altro, "PFF! PFF! PFF! PFF!", e lo fanno girare sul posto; poi si voltano tutti
-- verso di lui (cerchio arancione) e accendono insieme: "DECOLLO!", e il nemico parte in aria bruciacchiato.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local HULL = Color3.fromRGB(235, 235, 240)
	local FLAME = Color3.fromRGB(255, 150, 40)

	local function dock(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 55)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[2] or FLAME)
		local P = S.ground(G.pos(e))
		local R = 5
		local noz, fire, pos, tan = {}, {}, {}, {}
		for i = 1, 4 do
			local a = i * math.pi / 2
			local out = Vector3.new(math.cos(a), 0, math.sin(a))
			pos[i] = P + out * R + UP * 2
			tan[i] = Vector3.new(-out.Z, 0, out.X)
			noz[i] = S.part({ shape = "Cylinder", size = Vector3.new(1.8, 1.1, 1.1), color = HULL, mat = "Metal", life = 3.2 })
			fire[i] = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = c, neon = true, transp = 1, life = 3.2 })
		end
		local function aimNoz(i, look)
			if noz[i].Parent then
				noz[i].CFrame = CFrame.lookAt(pos[i], pos[i] + look) * CFrame.Angles(0, math.pi / 2, 0)
				fire[i].CFrame = CFrame.new(pos[i] - look * 1.2)
			end
		end
		-- i razzetti arrivano in volo e si agganciano
		for i = 1, 4 do
			local from = pos[i] + UP * 8 + tan[i] * 4
			S.anim(0.35, function(a)
				if noz[i].Parent then
					local p = from:Lerp(pos[i], S.ease.out(a))
					noz[i].CFrame = CFrame.lookAt(p, p - tan[i]) * CFrame.Angles(0, math.pi / 2, 0)
				end
			end, function()
				aimNoz(i, -tan[i])
			end)
		end
		S.say(P + UP * 7, "MANOVRA DI ATTRACCO!", c, 1)
		S.warn(P, 4, 0.7, c)
		-- quattro sbuffi in giro: lo fanno girare
		for i = 1, 4 do
			G.after(0.7 + (i - 1) * 0.2, function()
				if not u.alive then
					return
				end
				fire[i].Transparency = 0
				S.fx("cone", { c = c, dir = tan[i], from = pos[i], range = 5 })
				S.show("label", pos[i] + UP * 2, { tx = "PFF!", c = c, size = 0.6 })
				local n, list = S.hit(u, P, 4, 2 * k, { knock = 0, fx = item.fx, bag = bag })
				for j = 1, #list do
					if list[j].u.alive then
						G.knock(list[j].u, tan[i] * 14)
					end
				end
				G.after(0.15, function()
					if fire[i].Parent then
						fire[i].Transparency = 1
					end
				end, "propulsore")
			end, "propulsore")
		end
		-- si voltano verso il centro
		G.after(1.55, function()
			if not u.alive then
				return
			end
			for i = 1, 4 do
				local from = -tan[i]
				local to = G.flatDir(pos[i], P)
				S.anim(0.25, function(a)
					aimNoz(i, from:Lerp(to, a).Unit)
				end)
			end
			S.warn(P, 4.5, 0.75, FLAME)
			S.say(P + UP * 6, "3... 2... 1...", HULL, 0.7)
		end, "propulsore")
		-- DECOLLO!
		G.after(2.3, function()
			if not u.alive then
				return
			end
			for i = 1, 4 do
				fire[i].Transparency = 0
				fire[i].Size = Vector3.new(1.6, 1.6, 1.6)
			end
			S.show("label", P + UP * 8, { tx = "DECOLLO!", c = c, size = 1.3 })
			S.fx("blast", { c = c, pos = P, r = 4.5 })
			S.show("smoke", P, { c = HULL, n = 8, r = 4 })
			S.hit(u, P, 4.5, 8 * k, { knock = 6, up = 45, burn = 1.5, fx = item.fx, bag = bag })
			for i = 1, 4 do
				S.fly(noz[i], pos[i], pos[i] + UP * 14 + (pos[i] - P), 0.6, 2, function()
					S.remove(noz[i])
				end, 2)
				S.fade(fire[i], 0.3)
			end
		end, "propulsore")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.3, function()
				dock(ps, item)
			end, "propulsore")
		end,
	}
end
