-- CALAMITA DA FRIGO (stella R, force): attiri i nemici come i souvenir sul frigo, come sempre. Al primo uso
-- e poi ogni terzo, dalla tua tasca saltano fuori SEI calamitine ricordo che volano a terra sotto il nemico e
-- si incastrano una con l'altra, "CLIC! CLIC! CLIC!", in una grande CALAMITA-PUZZLE tonda con disegnato un
-- paesaggio inventato: mare, collina verde e un sole (il cerchio e' l'avviso). Sopra il nemico si accende una
-- "N" rossa, e anche la calamita e' una "N": "STESSO POLO!". Prima lo fa galleggiare a mezz'aria, poi
-- "BOING!", lo respinge in alto lontano. I pezzi si staccano e tornano in tasca a te: "COLLEZIONE COMPLETA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(225, 50, 70)
	local SEA = Color3.fromRGB(70, 150, 230)
	local SKY = Color3.fromRGB(160, 215, 255)
	local HILL = Color3.fromRGB(100, 200, 110)
	local SUN = Color3.fromRGB(255, 205, 50)
	local CREAM = Color3.fromRGB(250, 245, 230)
	local COLS = { SKY, SUN, SKY, HILL, SEA, SEA }
	local N = 6

	local function puzzle(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 45)
		if not (e and u.root) then
			return
		end
		w.puzzleT = G.now() + 3.4
		local k = S.mul(item)
		local bag = { item = item }
		local cR = item.colors[1] or RED
		local c = G.fxColor(item.fx, cR)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, 1)
		end
		local L = 3.3
		local rot = CFrame.lookAt(Vector3.new(0, 0, 0), d)
		local pieces = {}
		for i = 1, N do
			pieces[i] = S.part({ size = Vector3.new(2.5, 0.35, 2.3), color = COLS[i], life = L })
		end
		local hub = S.part({ shape = "Cylinder", size = Vector3.new(0.45, 2.2, 2.2), color = CREAM, life = L })
		local rim = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 7.4, 7.4), color = cR, life = L })
		rim.Transparency = 1
		-- glow: la calamita pulsa quando respinge; lift: quanto si alza il disco
		local st = { glow = 0, lift = 0, done = false }
		local function slot(i)
			return CFrame.new(P + UP * (0.35 + st.lift)) * rot * CFrame.Angles(0, i * math.pi * 2 / N, 0) * CFrame.new(0, 0, -2.1)
		end
		S.loop(function(dt, t)
			if not hub.Parent then
				return false
			end
			if st.done then
				local s = 1 + math.sin(t * 22) * 0.06 * st.glow
				for i = 1, N do
					if pieces[i].Parent then
						pieces[i].CFrame = slot(i) * CFrame.new(0, 0, -0.3 * st.glow * math.abs(math.sin(t * 11)))
						pieces[i].Size = Vector3.new(2.5 * s, 0.35, 2.3 * s)
					end
				end
			end
			hub.CFrame = CFrame.new(P + UP * (0.45 + st.lift)) * CFrame.Angles(0, 0, math.pi / 2)
			rim.CFrame = CFrame.new(P + UP * (0.2 + st.lift)) * CFrame.Angles(0, 0, math.pi / 2)
			return u.alive
		end, L)
		S.say(u.model, "LA MIA COLLEZIONE!", cR, 0.7)
		S.warn(P, 3.6, 0.75, c)
		-- le calamitine volano una alla volta dalla tasca al loro posto
		local from = G.pos(u) + UP * 1.5
		for i = 1, N do
			local p = pieces[i]
			p.CFrame = CFrame.new(from)
			G.after(0.05 + i * 0.08, function()
				if not p.Parent then
					return
				end
				local goal = slot(i)
				S.fly(p, from, goal.Position, 0.32, 3, function()
					if p.Parent then
						p.CFrame = goal
						S.show("label", goal.Position + UP * 2, { tx = "CLIC!", c = COLS[i], size = 0.6 })
					end
				end)
			end, "calamita_da_frigo")
		end
		S.seq({
			{ 0.82, function()
				if not u.alive then
					return
				end
				st.done = true
				rim.Transparency = 0.2
				S.show("label", P + UP * 6, { tx = "N", c = cR, size = 1.3 })
				S.say(P + UP * 2, "N", cR, 0.8)
				S.fx("force", { c = c, mode = "repel", pos = P + UP, r = 4, time = 0.5 })
				S.hit(u, P, 3.6, 3 * k, { knock = 0, up = 12, stun = 0.9, fx = item.fx, bag = bag })
			end },
			{ 1.0, function()
				S.say(P + UP * 9, "STESSO POLO!", cR, 0.7)
				S.warn(P, 3.8, 0.7, c)
				S.anim(0.65, function(a)
					st.glow = a
					st.lift = 0.4 * a
				end)
			end },
			{ 1.72, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "BOING!", c = c, size = 1.4 })
				S.show("ring", P + UP, { c = cR, r = 6 })
				S.shake(P, 0.5)
				S.hit(u, P, 3.8, 9 * k, { knock = 22, up = 30, fx = item.fx, bag = bag })
				S.anim(0.3, function(a)
					st.glow = 1 - a
					st.lift = 0.4 * (1 - a)
				end)
			end },
			{ 2.2, function()
				if not (u.alive and u.root) then
					return
				end
				st.done = false
				S.say(u.model, "COLLEZIONE COMPLETA!", cR, 0.8)
				local back = G.pos(u) + UP * 1.5
				for i = 1, N do
					local p = pieces[i]
					if p.Parent then
						S.fly(p, p.Position, back, 0.4 + i * 0.04, 3, function()
							S.remove(p)
						end)
					end
				end
				S.fade(hub, 0.3)
				S.fade(rim, 0.3)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() < (w.puzzleT or 0) then
				return
			end
			puzzle(ps, item, w)
		end,
	}
end
