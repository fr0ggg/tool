-- SACCO A PELO (stella G, potere): il pisolino che ti cura resta. In piu' accanto a te cade un sacco a pelo
-- con qualcuno che russa dentro ("Zzz..."): saltella da solo come un bruco fino al nemico (cerchio
-- d'avviso), si drizza in piedi e gli si infila addosso dalla testa. La cerniera sale da sola, "ZIIIP!",
-- e il nemico resta chiuso dentro, addormentato. Il sacco si agita sempre di piu' e poi lo sputa fuori
-- in aria: "PFUI!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(50, 100, 60)
	local ORANGE = Color3.fromRGB(240, 130, 40)
	local ZIP = Color3.fromRGB(230, 230, 230)

	local function nap(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c1 = item.colors[1] or GREEN
		local c2 = item.colors[2] or ORANGE
		local zc = G.fxColor(item.fx, ZIP)
		local foe = S.enemy(u, 45)
		local me = S.ground(G.pos(u))
		local fwd = foe and G.flatDir(me, G.pos(foe)) or S.dir(u, ps.aim)
		if fwd.Magnitude < 0.5 then
			fwd = S.dir(u, ps.aim)
		end
		local P = foe and S.ground(G.pos(foe)) or S.ground(me + fwd * 14)
		local from = S.ground(me + fwd * 3)
		local L, RAD = 5, 1.5
		local body = S.part({ shape = "Cylinder", size = Vector3.new(L, RAD * 2, RAD * 2), color = c1, mat = "Fabric", life = 3.6 })
		local hood = S.part({ shape = "Ball", size = Vector3.new(RAD * 2.3, RAD * 2.3, RAD * 2.3), color = c2, mat = "Fabric", life = 3.6 })
		local strip = S.part({ size = Vector3.new(L, 0.15, 0.2), color = zc, mat = "Metal", life = 3.6 })
		local tab = S.part({ size = Vector3.new(0.5, 0.3, 0.6), color = zc, neon = true, life = 3.6 })
		local pos, hop, tilt, zip, wob = from, 0, 0, 0, 0
		S.loop(function(dt, t)
			if not body.Parent then
				return false
			end
			local cf = S.face(pos + UP * (RAD + hop + tilt * (L / 2 - RAD)), fwd) * CFrame.Angles(0, math.pi / 2, 0)
			cf = cf * CFrame.Angles(0, 0, tilt * math.pi / 2) * CFrame.Angles(math.sin(t * 25) * wob, 0, 0)
			body.CFrame = cf
			hood.CFrame = cf * CFrame.new(L / 2, 0, 0)
			strip.CFrame = cf * CFrame.new(0, RAD, 0)
			tab.CFrame = cf * CFrame.new(-L / 2 + zip * L, RAD + 0.15, 0)
			return t < 3.6
		end, 3.7)
		S.say(hood, "Zzz...", c2, 0.9)
		-- tre saltelli fino al nemico
		S.anim(0.9, function(a)
			pos = from:Lerp(P - fwd * 0.5, a)
			hop = math.abs(math.sin(a * math.pi * 3)) * 2.2
		end)
		S.seq({
			{ 0.3, function()
				S.warn(P, 3.5, 0.95, c2)
			end },
			{ 1.0, function()
				hop = 0
				S.anim(0.25, function(a) tilt = S.ease.back(a) end)
			end },
			{ 1.25, function()
				if not u.alive then
					return
				end
				S.fx("poof", { c = c1, pos = P + UP * 2, r = 3 })
				local _, list = S.hit(u, P, 3.5, 6 * k, { knock = 0, fx = item.fx, bag = bag })
				for i = 1, #list do
					S.status(list[i].u, "sleep", 1.2, 1, u)
				end
				S.say(tab, "ZIIIP!", zc, 0.6)
				S.anim(0.4, function(a) zip = a end)
				S.show("glyphs", P + UP * 4, { tx = "Z", c = c2, n = 6, mode = "rise" })
			end },
			{ 1.8, function()
				S.warn(P, 3.5, 0.6, c2)
				S.anim(0.6, function(a) wob = a * 0.25 end)
			end },
			{ 2.4, function()
				wob = 0
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "PFUI!", c = c2 })
				S.fx("pop", { c = c1, pos = P + UP * 4, r = 3 })
				S.hit(u, P, 3.5, 5 * k, { knock = 18, up = 30, fx = item.fx, bag = bag })
				S.anim(0.3, function(a) zip = 1 - a end)
			end },
			{ 3.0, function()
				S.fade(body, 0.4)
				S.fade(hood, 0.4)
				S.fade(strip, 0.4)
				S.fade(tab, 0.4)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			nap(ps, item)
		end,
	}
end
