-- MODALITA' DIFFICILE (stella M, buff): picchi il doppio ma senza scudi, come sempre. In piu' accanto a te
-- spunta una grossa MANOPOLA DELLA DIFFICOLTA' e la giri: "CLIC! FACILE", "CLIC! NORMALE", "CLIC! DIFFICILE!".
-- A ogni scatto attorno al nemico spunta un nuovo anello di punte a cubetti, sempre piu' stretto (il cerchio
-- e' l'avviso). A fondo scala la manopola diventa rossa: "NESSUNA PIETA'!" e tutte le punte scattano in alto.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DARK = Color3.fromRGB(120, 10, 20)
	local BLACK = Color3.fromRGB(25, 20, 25)
	local STEEL = Color3.fromRGB(200, 200, 210)
	local STEPS = {
		{ ang = 27, tx = "FACILE", c = Color3.fromRGB(90, 220, 90), r = 7.5 },
		{ ang = -27, tx = "NORMALE", c = Color3.fromRGB(255, 200, 40), r = 5 },
		{ ang = -80, tx = "DIFFICILE!", c = Color3.fromRGB(255, 50, 40), r = 2.6 },
	}

	local function dial(ps, item)
		local u = ps.unit
		if not (u and u.alive) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cD = item.colors[1] or DARK
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 50, 40))
		local L = 3
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local D = G.pos(u) + side * 3.5 + UP * 4
		local face = CFrame.lookAt(D, D + d)
		local disk = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 3.6, 3.6), color = Color3.fromRGB(90, 220, 90), neon = true, cf = face * CFrame.Angles(0, math.pi / 2, 0), life = L })
		S.part({ shape = "Cylinder", size = Vector3.new(0.6, 4.2, 4.2), color = BLACK, cf = face * CFrame.new(0, 0, -0.1) * CFrame.Angles(0, math.pi / 2, 0), life = L })
		local needle = S.part({ size = Vector3.new(0.3, 1.7, 0.2), color = cD, life = L })
		local st = { ang = 80 }
		S.anim(L - 0.1, function()
			if needle.Parent then
				needle.CFrame = face * CFrame.Angles(0, 0, math.rad(st.ang)) * CFrame.new(0, 0.85, 0.4)
			end
		end)
		S.say(disk, "DIFFICOLTA'?", STEEL, 0.5)
		local spikes = {}
		for s = 1, #STEPS do
			G.after(0.15 + s * 0.35, function()
				if not u.alive then
					return
				end
				local stp = STEPS[s]
				local a0 = st.ang
				S.anim(0.12, function(a)
					st.ang = a0 + (stp.ang - a0) * a
				end)
				disk.Color = stp.c
				S.say(disk, "CLIC! " .. stp.tx, stp.c, 0.4)
				for j = 1, 4 do
					local a = (j + s * 0.5) * math.pi / 2
					local B = S.ground(P + Vector3.new(math.cos(a), 0, math.sin(a)) * stp.r)
					local sp = S.part({ size = Vector3.new(1, 1, 1), color = STEEL, mat = "Metal", cf = CFrame.new(B + UP * 0.2) * CFrame.Angles(math.pi / 4, 0, math.pi / 4), life = L })
					spikes[#spikes + 1] = { p = sp, B = B }
				end
				S.fx("spikes", { c = stp.c, pos = P, r = stp.r * 0.5 })
				if s == 3 then
					S.warn(P, 7.5, 0.8, c)
				end
			end, "modalita_difficile scatto")
		end
		S.seq({
			{ 2, function()
				if not u.alive then
					return
				end
				S.say(disk, "NESSUNA PIETA'!", c, 0.8)
				S.show("glyphs", P + UP * 2, { tx = "!", c = c, n = 8, mode = "burst" })
				for i = 1, #spikes do
					local sp = spikes[i]
					S.anim(0.12, function(a)
						if sp.p.Parent then
							sp.p.CFrame = CFrame.new(sp.B + UP * (0.2 + 2.6 * a)) * CFrame.Angles(math.pi / 4, a * 3, math.pi / 4)
						end
					end)
				end
				S.shake(P, 0.4)
				S.hit(u, P, 7.5, 13 * k, { knock = 12, up = 16, fx = item.fx, bag = bag })
			end },
			{ 2.5, function()
				for i = 1, #spikes do
					S.fade(spikes[i].p, 0.3)
				end
				S.fade(disk, 0.4)
				S.fade(needle, 0.4)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				dial(ps, item)
			end, "modalita_difficile")
		end,
	}
end
