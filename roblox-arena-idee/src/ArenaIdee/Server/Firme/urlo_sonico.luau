-- URLO SONICO (stella Q, force): l'urlo che spazza via chi hai davanti resta. Al primo urlo e poi ogni terzo
-- strilli cosi' forte che ti SCAPPA LA VOCE: dal megafono salta fuori una pallina viola fatta tutta di bocca
-- e tu resti li' a bisbigliare "...la mia voce!". La vocina saltella fino al nemico, prende fiato gonfiandosi
-- (il cerchio e' l'avviso) e gli strilla in faccia "AAAAAH!", poi torna da te con un salto: "ECCOLA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local VIOLET = Color3.fromRGB(160, 90, 230)
	local SILVER = Color3.fromRGB(205, 210, 220)
	local MOUTH = Color3.fromRGB(45, 15, 50)

	local function runaway(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			return
		end
		w.voceBusy = G.now() + 2.8
		local k = S.mul(item)
		local c1 = item.colors[1] or VIOLET
		local c2 = item.colors[2] or SILVER
		local c = G.fxColor(item.fx, c1)
		local O = G.pos(u)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local V = P - d * 3.5 + UP * 1.2
		local L = 2.9
		-- la vocina: pallina, boccona e due occhietti
		local body = S.part({ shape = "Ball", size = Vector3.new(2, 2, 2), color = c1, life = L })
		local mouth = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 1, 1.3), color = MOUTH, life = L })
		local eyeL = S.part({ shape = "Ball", size = Vector3.new(0.45, 0.45, 0.45), color = c2, neon = true, life = L })
		local eyeR = S.part({ shape = "Ball", size = Vector3.new(0.45, 0.45, 0.45), color = c2, neon = true, life = L })
		local st = { pos = O + UP * 2.5, s = 1, open = 0.5, face = d }
		S.loop(function(dt, t)
			if not body.Parent then
				return false
			end
			local s = st.s * (1 + math.sin(t * 18) * 0.04)
			local f = st.face
			local sd = Vector3.new(-f.Z, 0, f.X)
			body.Size = Vector3.new(2, 2, 2) * s
			body.CFrame = CFrame.new(st.pos)
			mouth.Size = Vector3.new(0.2, (0.3 + st.open) * s, 1.3 * s)
			mouth.CFrame = CFrame.lookAt(st.pos + f * 0.92 * s - UP * 0.15 * s, st.pos + f * 3) * CFrame.Angles(0, math.pi / 2, 0)
			eyeL.CFrame = CFrame.new(st.pos + f * 0.7 * s + UP * 0.5 * s + sd * 0.4 * s)
			eyeR.CFrame = CFrame.new(st.pos + f * 0.7 * s + UP * 0.5 * s - sd * 0.4 * s)
			return true
		end, L)
		local function hop(to, t, h)
			local from = st.pos
			S.anim(t, function(a)
				st.pos = from:Lerp(to, a) + UP * (h * 4 * a * (1 - a))
			end)
		end
		S.show("label", O + UP * 5, { tx = "POP!", c = c1, size = 0.8 })
		S.say(u.model, "...la mia voce!", c2, 1.1)
		S.seq({
			{ 0.15, function()
				hop(O:Lerp(V, 0.5), 0.35, 3)
				S.show("label", O:Lerp(P, 0.5) + UP * 4, { tx = "ah!", c = c1, size = 0.6 })
			end },
			{ 0.55, function()
				hop(V, 0.35, 3)
				S.warn(P, 4.5, 1.1, c)
			end },
			-- prende fiato: si gonfia e chiude la bocca
			{ 0.95, function()
				if not body.Parent then
					return
				end
				S.show("label", V + UP * 4, { tx = "HHHH...", c = c2, size = 0.7 })
				S.anim(0.6, function(a)
					st.s = 1 + 0.7 * S.ease.out(a)
					st.open = 0.5 * (1 - a)
				end)
			end },
			{ 1.65, function()
				if not (u.alive and body.Parent) then
					return
				end
				st.open = 1.4
				S.say(body, "AAAAAH!", c, 0.6)
				S.fx("cone", { c = c, dir = d, from = V, range = 10 })
				S.show("ring", P, { c = c1, c2 = c2, n = 3, r = 6 })
				S.show("glyphs", P + UP * 2, { tx = "!!", c = c1, n = 4, mode = "burst" })
				S.shake(P, 0.5)
				S.hit(u, V - d * 0.5, 7.5, 8 * k, { knock = 30, up = 10, fx = item.fx, bag = w })
			end },
			-- si sgonfia e torna a casa con un salto lungo
			{ 2.1, function()
				if not body.Parent then
					return
				end
				st.face = -d
				st.open = 0.3
				local from = st.pos
				local home = (u.alive and G.pos(u) or O) + UP * 2.5
				S.anim(0.6, function(a)
					st.s = 1.7 - 1.1 * a
					st.pos = from:Lerp(home, a) + UP * (6 * 4 * a * (1 - a))
				end, function()
					S.fade(body, 0.15)
					S.fade(mouth, 0.15)
					S.fade(eyeL, 0.15)
					S.fade(eyeR, 0.15)
					if u.alive then
						S.say(u.model, "ECCOLA!", c1, 0.7)
					end
				end)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() < (w.voceBusy or 0) then
				return
			end
			runaway(ps, item, w)
		end,
	}
end
