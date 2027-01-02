-- CREATORE DEL GIOCO (stella T, summon): lo sviluppatore entra in partita e ti aiuta a colpi di codice, come
-- sempre. Ogni tanto pero' si ferma, alza le mani e apre l'EDITOR: "MODALITA' EDITOR!". Sotto il nemico si
-- accende la griglia verde e lui piazza i blocchi a mano, uno per lato: "CLIC! CLIC! CLIC! CLIC!". Poi
-- "SPOSTA!": i quattro blocchi scivolano sulla griglia e si stringono sul nemico (il cerchio e' l'avviso),
-- "SALVATO!", e subito dopo si sbriciolano in pixel come una prova finita.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local NEON = Color3.fromRGB(90, 255, 120)
	local WHITE = Color3.fromRGB(240, 240, 245)
	local BLUE = Color3.fromRGB(80, 150, 255)
	local OFF, CELL = 6.5, 2.6

	local function edit(me, t, rec)
		if not (me.model and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cW = item.colors[1] or WHITE
		local cN = item.colors[2] or NEON
		local c = G.fxColor(item.fx, cN)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(G.pos(me), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local sd = Vector3.new(-d.Z, 0, d.X)
		local L = 3
		S.hold(me, 2.7)
		S.pose(me.model, "ArmL", CFrame.Angles(-2.3, 0, 0), 0.25)
		S.pose(me.model, "ArmR", CFrame.Angles(-2.3, 0, 0), 0.25)
		S.say(me.model, "MODALITA' EDITOR!", cN, 0.8)
		-- la griglia di debug: 4 righe per lato
		local grid = {}
		for i = 1, 8 do
			grid[i] = S.part({ size = Vector3.new(0.15, 0.06, OFF * 2.2), color = cN, neon = true, transp = 0.3, life = L })
		end
		local dirs = { d, sd, -d, -sd }
		local blocks = {}
		local st = { off = OFF, lock = false }
		for i = 1, 4 do
			G.after(0.25 + (i - 1) * 0.2, function()
				if not S.alive(rec) then
					return
				end
				local b = S.part({ size = Vector3.new(0.3, 0.3, 0.3), color = (i % 2 == 1) and cW or BLUE, mat = "SmoothPlastic", life = L })
				blocks[i] = b
				S.show("label", P + dirs[i] * OFF + UP * 3.5, { tx = "CLIC!", c = cN, size = 0.6 })
				S.anim(0.15, function(a)
					local s = 0.3 + (CELL - 0.3) * S.ease.back(a)
					b.Size = Vector3.new(s, s, s)
				end)
			end, "sviluppatore blocco")
		end
		S.loop(function()
			if not grid[1].Parent then
				return false
			end
			-- la griglia segue il nemico finche' non compare l'avviso, poi resta ferma
			if not st.lock and t.alive then
				P = S.ground(G.pos(t))
			end
			for i = 0, 3 do
				local o = (i - 1.5) * (OFF * 2 / 3)
				grid[i * 2 + 1].CFrame = S.face(P + sd * o + UP * 0.06, d)
				grid[i * 2 + 2].CFrame = S.face(P + d * o + UP * 0.06, sd)
			end
			for i = 1, 4 do
				if blocks[i] and blocks[i].Parent then
					blocks[i].CFrame = S.face(P + dirs[i] * st.off + UP * (CELL / 2), d)
				end
			end
			return S.alive(rec)
		end, L)
		S.seq({
			{ 0.95, function()
				if S.alive(rec) then
					st.lock = true
					S.warn(P, 3.6, 0.9, c)
				end
			end },
			{ 1.45, function()
				if not S.alive(rec) then
					return
				end
				S.say(me.model, "SPOSTA!", cN, 0.6)
				S.anim(0.4, function(a)
					st.off = OFF - (OFF - 1.5) * a * a
				end)
			end },
			{ 1.86, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.hit(me, P, 3.6, 8 * k, { stun = 0.8, knock = 6, fx = item.fx, bag = rec })
				S.show("label", P + UP * 6, { tx = "SALVATO!", c = cN, size = 1.2 })
				S.shake(P, 1.5)
			end },
			{ 2.3, function()
				S.pose(me.model, "ArmL", CFrame.new(), 0.25)
				S.pose(me.model, "ArmR", CFrame.new(), 0.25)
				for i = 1, 4 do
					if blocks[i] and blocks[i].Parent then
						S.fx("poof", { c = cN, pos = blocks[i].Position, r = 2 })
						S.show("glyphs", blocks[i].Position, { tx = "01", c = cN })
						blocks[i]:Destroy()
					end
				end
				for i = 1, #grid do
					S.fade(grid[i], 0.4)
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 30,
				pause = 2.7,
				fn = function(me, t)
					return edit(me, t, rec)
				end,
			}
		end,
	}
end
