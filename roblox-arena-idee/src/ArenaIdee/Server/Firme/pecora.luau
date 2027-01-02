-- PECORA (stella D, potere): la bolla di lana normale resta. In piu' accanto a te spunta una pecora
-- che bela "BEEE!": la sua lana si gonfia come una nuvola e tu ci rimbalzi sopra, altissimo ("BOING!").
-- Poi la pecora si tosa da sola ("ZAC ZAC!"): i batuffoli volano verso il nemico (cerchio bianco) e
-- gli piovono addosso. Chi viene colpito si addormenta contando pecore: "1 PECORA... 2 PECORE... Zzz".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOL = Color3.fromRGB(245, 245, 240)
	local DREAM = Color3.fromRGB(170, 190, 255)

	local function run(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local wool = G.fxColor(item.fx, item.colors[1] or WOOL)
		local dir = S.dir(u, ps.aim)
		local side = Vector3.new(-dir.Z, 0, dir.X)
		local at = S.ground(G.pos(u) + side * 4)
		local sheep = S.prop("quad", "sheep", { wool, item.colors[2] or Color3.fromRGB(60, 60, 60) }, 3)
		S.place(sheep, S.face(at, dir))
		S.remove(sheep, 4.5)
		S.say(sheep, "BEEE!", wool, 1)
		S.pose(sheep, "Tail", CFrame.Angles(0.6, 0, 0), 0.2)
		-- la lana si gonfia: quattro batuffoli che crescono sopra la pecora
		local puffs = {}
		for i = 1, 4 do
			puffs[i] = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = wool, mat = "Sand", life = 4 })
		end
		local offs = { Vector3.new(0, 0, 0), Vector3.new(1.4, 0.3, 0.6), Vector3.new(-1.3, 0.2, -0.5), Vector3.new(0.2, 0.9, -1.1) }
		S.anim(0.5, function(a)
			for i = 1, 4 do
				local s = 1 + 4 * S.ease.back(a)
				puffs[i].Size = Vector3.new(s, s * 0.8, s)
				puffs[i].CFrame = CFrame.new(at + UP * 3 + offs[i] * (0.6 + a))
			end
		end, function()
			if not (u.alive and u.root) then
				return
			end
			-- il rimbalzo sulla nuvola
			S.say(at + UP * 6, "BOING!", wool, 0.8)
			S.show("ring", at + UP * 3, { c = wool, r = 5, n = 2 })
			G.motion(u, "knock", Vector3.new(0, 110, 0) + dir * 20)
		end)
		-- la tosatura
		local e
		G.after(1, function()
			if not (u.alive and sheep.Parent) then
				return
			end
			S.say(sheep, "ZAC ZAC!", Color3.new(1, 1, 1), 0.8)
			e = S.enemy(u, 40)
			local P = e and S.ground(G.pos(e)) or S.ground(at + dir * 16)
			S.warn(P, 5, 0.9, wool)
			for i = 1, 4 do
				local pf = puffs[i]
				local to = P + Vector3.new(math.cos(i * 1.57), 0, math.sin(i * 1.57)) * (i == 1 and 0 or 2.5) + UP * 0.5
				G.after((i - 1) * 0.08, function()
					if pf.Parent then
						S.fly(pf, pf.Position, to, 0.8, 8, function()
							S.fade(pf, 0.3)
						end)
					end
				end, "batuffolo")
			end
			G.after(0.9, function()
				if not u.alive then
					return
				end
				S.show("glyphs", P + UP * 2, { tx = "Zzz", c = DREAM, n = 8, mode = "up", dur = 1.6 })
				local n, list = S.hit(u, P, 5, 5 * k, { knock = 5, fx = item.fx, bag = bag })
				for i = 1, #list do
					local v = list[i].u
					S.status(v, "sleep", 2, 1, u)
					S.say(v.model, "1 PECORA... 2 PECORE...", DREAM, 1.4)
				end
				if n > 0 then
					G.after(1.4, function()
						if list[1] and list[1].u.alive then
							S.say(list[1].u.model, "Zzz...", DREAM, 1)
						end
					end, "zzz")
				end
				if sheep.Parent then
					S.say(sheep, "BE-E-E!", wool, 0.8)
					S.fade(sheep, 0.6)
				end
			end, "pioggia di lana")
		end, "tosatura")
	end

	return {
		route = "power",
		onUse = function(ps, item)
			run(ps, item)
		end,
	}
end
