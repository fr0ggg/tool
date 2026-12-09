-- ALFIERE (stella T, summon): l'alfiere carica sempre in diagonale, come sempre. In piu' ogni tanto sotto il
-- nemico si stende una scacchiera 5x5 e un alfierino ci entra di corsa: "IO VADO SOLO IN OBLIQUO!". Fa il
-- GIRO DI SPONDA: quattro diagonali una dopo l'altra, rimbalzando sui bordi come una palla da biliardo e
-- lasciando una scia che chiude il nemico in un rombo, sempre sulle caselle chiare. Poi salta nell'angolo,
-- la DIAGONALE LUNGA si accende di rosso (l'avviso) e "TUTTA DIAGONALE!": la attraversa d'un fiato.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LIGHT = Color3.fromRGB(240, 225, 195)
	local WOOD = Color3.fromRGB(110, 70, 45)
	local RED = Color3.fromRGB(235, 60, 50)
	local CS = 2.3
	local LOOP = { { 0, -2 }, { 2, 0 }, { 0, 2 }, { -2, 0 }, { 0, -2 } }

	local function ride(me, t, rec)
		if not (t and t.alive and me.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cW = item.colors[1] or Color3.fromRGB(245, 245, 240)
		local cB = item.colors[2] or Color3.fromRGB(40, 40, 45)
		local c = G.fxColor(item.fx, RED)
		local A = S.ground(me.pos)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(A, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local sd = Vector3.new(-d.Z, 0, d.X)
		S.hold(me, 3.4)
		me.facing = d
		local L = 3.5
		local function cell(x, z)
			return P + sd * (x * CS) + d * (z * CS)
		end
		local board = S.part({ size = Vector3.new(CS * 5 + 0.6, 0.2, CS * 5 + 0.6), color = WOOD, mat = "Wood", life = L, cf = S.face(P + UP * 0.1, d) })
		local squares = {}
		for x = -2, 2 do
			for z = -2, 2 do
				if (x + z) % 2 == 0 then
					squares[#squares + 1] = S.part({ size = Vector3.new(CS - 0.1, 0.22, CS - 0.1), color = LIGHT, life = L, cf = S.face(cell(x, z) + UP * 0.12, d) })
				end
			end
		end
		local function lane(a, b, col, tr, life)
			local pa, pb = a + UP * 0.3, b + UP * 0.3
			return S.part({ size = Vector3.new(0.5, 0.1, (pb - pa).Magnitude), color = col, neon = true, transp = tr, life = life, cf = CFrame.lookAt((pa + pb) / 2, pb) })
		end
		-- l'alfiere: base, corpo, collare, testa, pallino (un pezzo degli scacchi semplice)
		local pc = {
			{ S.part({ shape = "Cylinder", size = Vector3.new(0.5, 2, 2), color = cW, life = L }), 0.25, true },
			{ S.part({ shape = "Cylinder", size = Vector3.new(2, 1, 1), color = cW, life = L }), 1.4, true },
			{ S.part({ shape = "Cylinder", size = Vector3.new(0.3, 1.5, 1.5), color = cW, life = L }), 2.45, true },
			{ S.part({ shape = "Ball", size = Vector3.new(1.2, 1.6, 1.2), color = cW, life = L }), 3.3, false },
			{ S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = cB, life = L }), 4.25, false },
		}
		local st = { pos = cell(0, -2), hop = 0, lean = 0, dir = d }
		S.loop(function()
			if not pc[1][1].Parent then
				return false
			end
			local base = CFrame.lookAt(st.pos, st.pos + st.dir) * CFrame.Angles(-st.lean, 0, 0)
			for i = 1, #pc do
				local p = pc[i]
				local cf = base * CFrame.new(0, p[2] + st.hop, 0)
				p[1].CFrame = p[3] and (cf * CFrame.Angles(0, 0, math.pi / 2)) or cf
			end
			return S.alive(rec)
		end, L)
		S.say(me.model, "IO VADO SOLO IN OBLIQUO!", cW, 0.7)
		S.fx("poof", { c = cW, pos = st.pos, r = 2 })
		for i = 1, 4 do
			lane(cell(LOOP[i][1], LOOP[i][2]), cell(LOOP[i + 1][1], LOOP[i + 1][2]), c, 0.75, 1.3)
		end
		local seen = {}
		local function leg(i)
			local a = cell(LOOP[i][1], LOOP[i][2])
			local b = cell(LOOP[i + 1][1], LOOP[i + 1][2])
			st.dir = G.flatDir(a, b)
			st.lean = 0.25
			local last = a
			S.anim(0.26, function(x)
				st.pos = a:Lerp(b, x)
				S.sweep(me, last, st.pos, 1.3, 3 * k, { knock = 10, fx = item.fx, bag = rec }, seen)
				last = st.pos
			end, function()
				lane(a, b, cW, 0.3, L - 0.6 - i * 0.3)
				S.show("label", b + UP * 4, { tx = (i == 4) and "ROMBO!" or "DI SPONDA!", c = cW, size = 0.7 })
			end)
		end
		local steps = {}
		for i = 1, 4 do
			steps[#steps + 1] = { 0.55 + (i - 1) * 0.3, function()
				leg(i)
			end }
		end
		S.seq(steps)
		local C1, C2 = cell(-2, -2), cell(2, 2)
		S.seq({
			{ 1.8, function()
				st.lean = 0
				local from = st.pos
				S.anim(0.25, function(x)
					st.pos = from:Lerp(C1, x)
					st.hop = math.sin(x * math.pi) * 2
				end)
				st.dir = G.flatDir(C1, C2)
				lane(C1, C2, RED, 0.35, 0.85)
				S.warn(P, 2.6, 0.85, c)
				S.say(P + UP * 6, "DIAGONALE LUNGA...", RED, 0.6)
			end },
			{ 2.65, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				st.lean = 0.45
				local hit = {}
				local last = C1
				S.show("label", P + UP * 6, { tx = "TUTTA DIAGONALE!", c = cW, size = 1.2 })
				S.anim(0.3, function(x)
					st.pos = C1:Lerp(C2, x)
					S.sweep(me, last, st.pos, 2.2, 10 * k, { knock = 26, up = 10, fx = item.fx, bag = rec }, hit)
					last = st.pos
				end, function()
					st.lean = 0
					S.fx("pulse", { c = cW, pos = C2, r = 3 })
				end)
			end },
			{ 3.1, function()
				S.say(pc[4][1], "SEMPRE IN DIAGONALE!", cW, 0.4)
				for i = 1, #pc do
					S.fade(pc[i][1], 0.3)
				end
				S.fade(board, 0.3)
				for i = 1, #squares do
					S.fade(squares[i], 0.3)
				end
				S.release(me)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 32,
				pause = 3.4,
				next = G.now() + 0.4,
				fn = function(me, t)
					return ride(me, t, rec)
				end,
			}
		end,
	}
end
