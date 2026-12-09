-- SPALLA DELL'EROE (stella Q, summon): il piccolo aiutante velocissimo salta addosso ai nemici, come sempre.
-- Ogni tanto grida "CI PENSO IO, CAPO!" e fa i GIRI DI VELOCITA' attorno al nemico, cosi' veloce che dietro
-- di lui restano quattro copie verdi trasparenti (il cerchio e' l'avviso): due giri, due colpi di vento.
-- Poi si ferma in posa, "TA-DAAA!", e gli piomba addosso con un salto... ma adesso gli gira la testa: "@_@".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(80, 220, 100)
	local YEL = Color3.fromRGB(255, 220, 60)
	local GHOSTS = 4

	local function laps(me, t, rec)
		if not (t and t.alive and me.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cG = item.colors[1] or GREEN
		local cY = item.colors[2] or YEL
		local c = G.fxColor(item.fx, cG)
		local P = S.ground(G.pos(t))
		local start = me.pos
		local d = G.flatDir(start, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, 1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local R = 6
		local a0 = 0
		S.hold(me, 3)
		S.say(me.model, "CI PENSO IO, CAPO!", cY, 0.8)
		local ghosts = {}
		for i = 1, GHOSTS do
			ghosts[i] = S.part({ size = Vector3.new(1.6, 3.2, 1), color = cG, neon = true, transp = 0.4 + i * 0.12, life = 2.2, cf = CFrame.new(start) })
		end
		local function ring(th)
			return S.ground(P + (side * math.sin(th) - d * math.cos(th)) * R)
		end
		S.warn(P, R - 0.5, 1.05, c)
		local st = { th = a0 }
		-- corre al cerchio, poi due giri
		S.anim(0.2, function(a)
			if me.alive then
				me.pos = start:Lerp(ring(a0), a)
			end
		end)
		G.after(0.2, function()
			S.anim(1.6, function(a)
				if not me.alive then
					return
				end
				st.th = a0 + a * math.pi * 4
				me.pos = ring(st.th)
				me.facing = G.flatDir(me.pos, ring(st.th + 0.3))
				for i = 1, GHOSTS do
					local g = ghosts[i]
					if g.Parent then
						g.CFrame = CFrame.new(ring(st.th - i * 0.35) + UP * 2)
					end
				end
			end, function()
				for i = 1, GHOSTS do
					S.fade(ghosts[i], 0.3)
				end
			end)
		end, "spalla_eroe")
		local function gust(word)
			if not (me.alive and S.alive(rec)) then
				return
			end
			S.show("label", P + UP * 6, { tx = word, c = cG, size = 1.1 })
			S.show("ring", P + UP * 0.5, { c = cG, r = R })
			S.fx("vortex", { c = cG, pos = P, r = R - 1, time = 0.5 })
			local n, list = S.hit(me, P, R - 0.5, 3 * k, { knock = 0, fx = item.fx, bag = rec })
			for i = 1, #list do
				S.status(list[i].u, "confuse", 1)
			end
		end
		S.seq({
			{ 1.0, function()
				gust("ZIIIP!")
				S.warn(P, R - 0.5, 0.8, c)
			end },
			{ 1.8, function()
				gust("ZOOOM!")
			end },
			{ 1.85, function()
				if not me.alive then
					return
				end
				S.say(me.model, "TA-DAAA!", cY, 0.6)
				S.show("sparkle", G.pos(me) + UP * 3, { c = cY, n = 8 })
				S.warn(P, 3.5, 0.65, c)
			end },
			{ 2.05, function()
				if not me.alive then
					return
				end
				local p0 = me.pos
				local p1 = S.ground(P + G.flatDir(P, p0) * 1.5)
				S.anim(0.45, function(a)
					if me.alive then
						me.pos = p0:Lerp(p1, a)
						me.hover = math.sin(a * math.pi) * 7
					end
				end, function()
					me.hover = 0
				end)
			end },
			{ 2.5, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("label", P + UP * 7, { tx = "AIUTANTE IN AZIONE!", c = cY, size = 1.2 })
				S.fx("thud", { pos = P, r = 3.5 })
				S.hit(me, P, 3.5, 6 * k, { knock = 10, up = 20, fx = item.fx, bag = rec })
			end },
			{ 2.65, function()
				if not me.alive then
					return
				end
				S.show("glyphs", G.pos(me) + UP * 4, { tx = "@", c = cG, n = 5, mode = "orbit" })
				S.say(me.model, "MI GIRA LA TESTA...", cG, 0.8)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 6,
				range = 30,
				pause = 3,
				fn = function(me, t)
					return laps(me, t, rec)
				end,
			}
		end,
	}
end
