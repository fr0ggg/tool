-- TOPPA (stella L, buff): il rattoppo veloce che ti cura resta, e sul petto ti resta cucita una toppa
-- ("TOPPA CUCITA!"). In piu' le toppe avanzate corrono sotto il nemico e, una dopo l'altra, si cuciono
-- insieme in una COPERTA PATCHWORK a quadri colorati ("CUCI CUCI", il cerchio e' l'avviso) che lo tiene
-- incollato. Poi una mano invisibile prende la coperta e la sbatte come un tappeto: "FLAP!", in aria!
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local THREAD = Color3.fromRGB(250, 240, 200)
	local PAL = {
		Color3.fromRGB(60, 110, 220), Color3.fromRGB(220, 60, 60), Color3.fromRGB(250, 200, 60),
		Color3.fromRGB(90, 180, 90), Color3.fromRGB(240, 150, 200), Color3.fromRGB(150, 100, 200),
	}
	local SQ = 2.4

	local function quilt(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		local k = S.mul(item)
		local bag = { item = item }
		local c1 = item.colors[1] or PAL[1]
		local c2 = item.colors[2] or PAL[2]
		local c = G.fxColor(item.fx, c2)
		-- la toppa cucita sul petto
		local patch = S.part({ size = Vector3.new(1.4, 1.4, 0.15), color = c2, mat = "Fabric", life = 1.4 })
		S.anim(1.2, function()
			if u.alive and u.root and patch.Parent then
				patch.CFrame = u.root.CFrame * CFrame.new(0.5, 0.6, -1.05) * CFrame.Angles(0, 0, 0.3)
			end
		end, function()
			S.fade(patch, 0.2)
		end)
		S.say(u.model, "TOPPA CUCITA!", c1, 0.8)
		if not e then
			return
		end
		local E = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), E)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local cf0 = S.face(E, d)
		local L = 2.6
		local sq = {}
		local st = { wave = 0, lift = 0 }
		for i = 1, 9 do
			local col = (i % 3 == 1) and c1 or ((i % 3 == 2) and c2 or PAL[(i % 6) + 1])
			local gx, gz = ((i - 1) % 3) - 1, math.floor((i - 1) / 3) - 1
			local p = S.part({ size = Vector3.new(SQ - 0.1, 0.2, SQ - 0.1), color = col, mat = "Fabric", transp = 1, life = L })
			sq[i] = { p, gx, gz }
		end
		local seams = {}
		for j = 1, 4 do
			seams[j] = S.part({ size = (j <= 2) and Vector3.new(0.12, 0.25, SQ * 3) or Vector3.new(SQ * 3, 0.25, 0.12), color = THREAD, neon = true, transp = 1, life = L })
		end
		S.loop(function(dt, t)
			if not sq[1][1].Parent then
				return false
			end
			for i = 1, 9 do
				local q = sq[i]
				local y = 0.15 + math.sin(t * 16 + q[3] * 1.4) * st.wave + st.lift
				q[1].CFrame = cf0 * CFrame.new(q[2] * SQ, y, q[3] * SQ) * CFrame.Angles(math.cos(t * 16 + q[3] * 1.4) * st.wave * 0.25, 0, 0)
			end
			for j = 1, 4 do
				local off = (j % 2 == 1) and -SQ / 2 or SQ / 2
				local y = 0.2 + st.lift
				seams[j].CFrame = cf0 * ((j <= 2) and CFrame.new(off, y, 0) or CFrame.new(0, y, off))
			end
			return true
		end, L)
		S.warn(E, 4.4, 0.75, c)
		S.show("label", E + UP * 5, { tx = "CUCI CUCI", c = THREAD, size = 0.8 })
		for i = 1, 9 do
			G.after(0.06 * i, function()
				if sq[i][1].Parent then
					sq[i][1].Transparency = 0
				end
			end, "toppa quadro")
		end
		S.seq({
			{ 0.65, function()
				for j = 1, 4 do
					if seams[j].Parent then
						seams[j].Transparency = 0
					end
				end
			end },
			{ 0.75, function()
				if not u.alive then
					return
				end
				S.show("label", E + UP * 6, { tx = "RATTOPPATO!", c = c1, size = 1 })
				local _, list = S.hit(u, E, 4.4, 3 * k, { knock = 0, fx = item.fx, bag = bag })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "glue", 1.1, 1, u)
				end
			end },
			{ 1.0, function()
				S.say(E + UP * 7, "SBATTI LA COPERTA!", c, 0.7)
				S.warn(E, 4.6, 0.6, c)
				S.anim(0.6, function(a)
					st.wave = 0.9 * a
				end)
			end },
			{ 1.6, function()
				st.wave = 0
				S.anim(0.25, function(a)
					st.lift = 5 * math.sin(a * math.pi)
				end)
				if not u.alive then
					return
				end
				S.show("label", E + UP * 7, { tx = "FLAP!", c = c2, size = 1.4 })
				S.fx("poof", { c = Color3.fromRGB(230, 220, 200), pos = E + UP, r = 4 })
				S.hit(u, E, 4.6, 7 * k, { knock = 6, up = 22, fx = item.fx, bag = bag })
			end },
			{ 2.0, function()
				for i = 1, 9 do
					S.fade(sq[i][1], 0.4)
				end
				for j = 1, 4 do
					S.fade(seams[j], 0.3)
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			quilt(ps, item)
		end,
	}
end
