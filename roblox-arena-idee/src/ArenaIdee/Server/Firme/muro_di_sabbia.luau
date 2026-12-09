-- MURO DI SABBIA (stella M, build): la duna sale come un muro che blocca e rallenta, come sempre. Ma davanti
-- al muro spunta una DUNA DORMIGLIONA col berretto da notte: occhi chiusi, "ZZZ...". Prende fiato
-- gonfiandosi e "RONF!": russa un ventaglio di sabbia sul nemico. Poi borbotta nel sonno "ALTRI CINQUE
-- MINUTI..." e si gira dall'altra parte: rotola lungo la corsia e lo travolge, "PATAFLOMP!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SAND = Color3.fromRGB(225, 195, 130)
	local OCHRE = Color3.fromRGB(195, 140, 65)
	local CAP = Color3.fromRGB(90, 110, 220)
	local LID = Color3.fromRGB(120, 85, 50)
	local DARK = Color3.fromRGB(60, 40, 25)

	local function dune(rec, u, spot)
		local item = rec.item
		local k = S.mul(item)
		local cS = item.colors[1] or SAND
		local cO = item.colors[2] or OCHRE
		local c = G.fxColor(item.fx, cO)
		local e = S.enemy(u, 55)
		local here = S.ground(G.pos(u))
		local P = S.ground(e and G.pos(e) or spot)
		local d = G.flatDir(here, P)
		if d.Magnitude < 0.1 then
			d = S.dir(u)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local Rd = 2.6
		local O = here + d * math.clamp((P - here).Magnitude * 0.35, 3, 7) + side * 3
		local L = 3.6
		local ball = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = cS, mat = "Sand", life = L })
		local lidL = S.part({ size = Vector3.new(1.1, 0.25, 0.3), color = LID, life = L })
		local lidR = S.part({ size = Vector3.new(1.1, 0.25, 0.3), color = LID, life = L })
		local mouth = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 0.6, 0.6), color = DARK, life = L })
		local cap = S.part({ size = Vector3.new(1.6, 2.2, 1.6), color = CAP, life = L })
		local pom = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = Color3.fromRGB(250, 250, 250), life = L })
		local look = G.flatDir(O, P)
		if look.Magnitude < 0.1 then
			look = d
		end
		local axis = UP:Cross(look)
		local st = { pos = O, s = 0.1, roll = 0, m = 0.6 }
		S.loop(function()
			if not ball.Parent then
				return false
			end
			local r = Rd * st.s
			local cf = CFrame.lookAt(st.pos + UP * (r * 0.75), st.pos + UP * (r * 0.75) + look)
			cf = CFrame.new(cf.Position) * CFrame.fromAxisAngle(axis, st.roll) * (cf - cf.Position)
			ball.Size = Vector3.new(r * 2, r * 2, r * 2)
			ball.CFrame = cf
			lidL.CFrame = cf * CFrame.new(-r * 0.35, r * 0.3, -r * 0.93)
			lidR.CFrame = cf * CFrame.new(r * 0.35, r * 0.3, -r * 0.93)
			mouth.Size = Vector3.new(0.3, st.m, st.m)
			mouth.CFrame = cf * CFrame.new(0, -r * 0.25, -r * 0.97) * CFrame.Angles(0, math.pi / 2, 0)
			cap.CFrame = cf * CFrame.new(r * 0.15, r * 1.05, 0) * CFrame.Angles(0, 0, -0.35)
			pom.CFrame = cf * CFrame.new(r * 0.6, r * 1.95, 0)
			return true
		end, L)
		S.fx("build", { c = cS, pos = O, r = 3 })
		S.anim(0.35, function(a)
			st.s = 0.1 + 0.9 * S.ease.back(a)
		end)
		S.show("glyphs", O + UP * 5, { tx = "Z", c = Color3.fromRGB(255, 255, 255), n = 4, mode = "rise" })
		S.say(O + UP * 7, "ZZZ...", cS, 0.6)
		local mo = O + look * Rd + UP * 1.5
		S.seq({
			{ 0.4, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.say(ball, "HHHNNN...", cO, 0.6)
				S.anim(0.6, function(a)
					st.s = 1 + 0.25 * a
					st.m = 0.6 + 0.4 * a
				end)
				S.fx("cone", { c = c, dir = look, from = mo, range = 16 })
				S.warn(P, 3.5, 0.75, c)
			end },
			{ 1.15, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.anim(0.25, function(a)
					st.s = 1.25 - 0.25 * a
					st.m = 1 + 0.8 * math.sin(a * math.pi)
				end)
				S.show("label", mo + UP * 3, { tx = "RONF!", c = cO, size = 1.3 })
				S.show("smoke", P + UP, { c = cS, n = 8 })
				S.cone(u, mo, look, 18, 45, 5 * k, { knock = 18, slow = 2, fx = item.fx, bag = rec })
			end },
			{ 1.6, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.say(ball, "ALTRI CINQUE MINUTI...", cS, 0.8)
				local len = (P - O).Magnitude + 3
				local mid = O + look * (len / 2) + UP * 0.08
				S.part({ size = Vector3.new(Rd * 2, 0.08, len), cf = CFrame.lookAt(mid, mid + look), color = c, neon = true, transp = 0.5, life = 0.75 })
				S.warn(P, 3.5, 0.75, c)
			end },
			{ 2.35, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local from = st.pos
				local to = P + look * 3
				local last = from
				local seen = {}
				S.anim(0.45, function(a)
					st.pos = from:Lerp(to, a)
					st.roll = (st.pos - from).Magnitude / Rd
					if u.alive then
						S.sweep(u, last + UP * 1.5, st.pos + UP * 1.5, Rd, 7 * k, { knock = 22, up = 8, stun = 0.5, fx = item.fx, bag = rec }, seen)
					end
					last = st.pos
				end, function()
					S.show("label", to + UP * 5, { tx = "PATAFLOMP!", c = cO, size = 1.3 })
					S.fx("poof", { c = cS, pos = to + UP, r = 4 })
					S.fade(ball, 0.4)
					S.fade(lidL, 0.3)
					S.fade(lidR, 0.3)
					S.fade(mouth, 0.3)
					S.fade(cap, 0.4)
					S.fade(pom, 0.4)
				end)
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.8
			rec.expires = G.now() + 3.8
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			S.base(u, rec.item, { pos = spot }, rec.ps)
			G.after(0.25, function()
				if S.alive(rec) and u.alive then
					dune(rec, u, spot)
				end
			end, "muro di sabbia")
		end,
	}
end
