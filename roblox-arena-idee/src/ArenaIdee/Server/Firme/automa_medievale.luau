-- AUTOMA MEDIEVALE (stella S, transform): ingranaggi e molle, diventi un cavaliere a carica, come sempre. In
-- piu' accanto a te compare un piccolo CAVALIERE DI LATTA giocattolo, senza armi e con una grossa chiave
-- sulla schiena: "CRIC CRIC CRIC", si carica e marcia a scatti verso il nemico. "TOC!": ci sbatte contro, fa
-- dietrofront, due passi... si rigira e "TOC!" di nuovo (i cerchi sono l'avviso). Al terzo giro la molla e'
-- troppo carica: "TROPPA CARICA!", gira su se' stesso a braccia larghe come una girandola di latta e
-- spazza via tutto, poi rallenta, "tic... tac... tic...", e si ferma impalato.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BRONZE = Color3.fromRGB(185, 125, 60)
	local IRON = Color3.fromRGB(140, 140, 150)
	local GOLD = Color3.fromRGB(240, 195, 70)

	local function toy(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cB = item.colors[1] or BRONZE
		local cI = item.colors[2] or IRON
		local cG = item.colors[3] or GOLD
		local c = G.fxColor(item.fx, cG)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 5
		local knight = S.prop("biped", "knight", { cB, cI, cG }, 3.6)
		S.remove(knight, L)
		local stem = S.part({ size = Vector3.new(0.3, 0.3, 1.2), color = cG, mat = "Metal", life = L })
		local bow = S.part({ size = Vector3.new(0.25, 1.4, 0.6), color = cG, mat = "Metal", life = L })
		local B = S.ground(P - d * 2.4)
		local st = { pos = S.ground(G.pos(u) + side * 3), face = d, yaw = 0, key = 0, keyRate = 10, walk = 0, spin = 0 }
		S.loop(function(dt, t)
			if not (stem.Parent and knight.Parent and u.alive) then
				return false
			end
			st.key = st.key + st.keyRate * dt
			local wob = math.sin(t * 16) * 0.12 * st.walk
			local cf = S.face(st.pos + UP * (1.8 + math.abs(wob) * 0.8), st.face) * CFrame.Angles(0, st.yaw + st.spin, wob)
			S.place(knight, cf)
			local back = cf * CFrame.new(0, 0.4, 0.9)
			stem.CFrame = back * CFrame.new(0, 0, 0.3)
			bow.CFrame = back * CFrame.new(0, 0, 0.9) * CFrame.Angles(0, 0, st.key)
			return true
		end, L)
		local function walk(to, time)
			local from = st.pos
			st.walk = 1
			S.anim(time, function(a)
				st.pos = from:Lerp(to, a)
			end, function()
				st.walk = 0
			end)
		end
		local function turn(time)
			local y0 = st.yaw
			S.anim(time, function(a)
				st.yaw = y0 + math.pi * a
			end)
		end
		local function toc(n)
			if not u.alive then
				return
			end
			S.show("label", P + UP * (5 + n * 0.5), { tx = "TOC!", c = cI, size = 1 + n * 0.15 })
			S.fx("pop", { c = cG, pos = B + d * 1.5 + UP * 2, r = 2 })
			S.hit(u, P, 3.2, 3 * k, { knock = 16, stun = 0.5, fx = item.fx, bag = bag })
		end
		S.fx("spawn", { c = cG, pos = st.pos, r = 2.5 })
		S.say(knight, "CRIC CRIC CRIC", cG, 0.6)
		S.seq({
			{ 0.35, function()
				S.warn(P, 3.2, 1.25, c)
				walk(B, 0.6)
				st.keyRate = 5
			end },
			{ 0.95, function()
				toc(1)
				turn(0.2)
			end },
			{ 1.2, function()
				walk(S.ground(B - d * 2.2), 0.35)
			end },
			{ 1.3, function()
				S.warn(P, 3.2, 1.0, c)
			end },
			{ 1.6, function()
				turn(0.2)
			end },
			{ 1.85, function()
				walk(B, 0.3)
			end },
			{ 2.2, function()
				toc(2)
			end },
			{ 2.3, function()
				S.say(knight, "TROPPA CARICA!", cG, 0.8)
				st.keyRate = 40
				S.warn(B, 5, 0.75, c)
				S.pose(knight, "ArmL", CFrame.Angles(0, 0, -1.4), 0.2)
				S.pose(knight, "ArmR", CFrame.Angles(0, 0, 1.4), 0.2)
			end },
			{ 3.05, function()
				if not u.alive then
					return
				end
				S.show("label", B + UP * 7, { tx = "VRRRRR!", c = cB, size = 1.3 })
				S.show("ring", B + UP * 1.5, { c = cG, r = 5, n = 2 })
				S.hit(u, B, 5, 8 * k, { knock = 34, up = 10, fx = item.fx, bag = bag })
				local s0 = st.spin
				S.anim(1.4, function(a)
					st.spin = s0 + (a * 2 - a * a) * math.pi * 7
					st.keyRate = 40 * (1 - a)
				end)
			end },
			{ 3.7, function()
				S.say(knight, "tic... tac... tic...", cI, 0.9)
			end },
			{ 4.5, function()
				S.fade(stem, 0.4)
				S.fade(bow, 0.4)
				S.fade(knight, 0.4)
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
				toy(ps, item)
			end, "automa_medievale")
		end,
	}
end
