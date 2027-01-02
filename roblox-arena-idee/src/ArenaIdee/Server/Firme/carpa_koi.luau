-- CARPA KOI (stella N, summon): le tre carpe del laghetto saltano addosso ai nemici e lasciano monete come
-- sempre. Ogni tanto pero' una chiede: "E' ORA DELLA PAPPA?". Sul nemico piovono i granelli di mangime
-- (cerchio d'avviso) e da terra sale una BOCCONA di carpa arancione, rotonda, che fa "GLUB GLUB" e se lo
-- risucchia: "SLURP!". La bocca si chiude, mastica, ci pensa su... e lo risputa in aria: "PTUH! NON E'
-- MANGIME!". Poi riaffonda tra le bollicine.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ORANGE = Color3.fromRGB(255, 130, 40)
	local WHITE = Color3.fromRGB(250, 245, 235)
	local DARK = Color3.fromRGB(35, 20, 25)
	local FOOD = Color3.fromRGB(170, 120, 60)
	local N = 8

	local function gulp(me, t, rec)
		if rec.koiBusy or not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		rec.koiBusy = true
		local item = rec.item
		local k = S.mul(item)
		local cO = item.colors[1] or ORANGE
		local cW = item.colors[2] or WHITE
		local c = G.fxColor(item.fx, cO)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(G.pos(me), P)
		local L = 3.2
		S.say(me.model, "E' ORA DELLA PAPPA?", cO, 0.8)
		S.show("glyphs", P + UP * 7, { tx = "•", c = FOOD, n = 16, r = 2.5, mode = "rain", dur = 0.8 })
		S.warn(P, 4, 0.9, c)
		local lips = {}
		for i = 1, N do
			lips[i] = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6), color = (i % 3 == 0) and cW or cO, life = L })
		end
		local throat = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 5, 5), color = DARK, life = L })
		local eyeL = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = DARK, life = L })
		local eyeR = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = DARK, life = L })
		local side = Vector3.new(-d.Z, 0, d.X)
		-- y = quanto e' uscita la bocca, open = apertura (raggio dell'anello), chew = masticare
		local st = { y = -4, open = 3, chew = 0 }
		S.loop(function(dt, tt)
			if not throat.Parent then
				return false
			end
			local r = st.open * (1 + math.sin(tt * 14) * 0.08 * st.chew)
			local base = P + UP * st.y
			for i = 1, N do
				local a = i / N * math.pi * 2
				lips[i].CFrame = CFrame.new(base + Vector3.new(math.cos(a) * r, 0.6, math.sin(a) * r))
			end
			throat.Size = Vector3.new(0.2, r * 2, r * 2)
			throat.CFrame = CFrame.new(base + UP * 0.3) * CFrame.Angles(0, 0, math.pi / 2)
			eyeL.CFrame = CFrame.new(base + UP * 0.8 - d * (r + 1.6) + side * 1.4)
			eyeR.CFrame = CFrame.new(base + UP * 0.8 - d * (r + 1.6) - side * 1.4)
			return S.alive(rec)
		end, L)
		S.seq({
			{ 0.5, function()
				S.anim(0.35, function(a)
					st.y = -4 + 4 * S.ease.out(a)
				end)
				S.say(P + UP * 4, "GLUB GLUB", cO, 0.5)
				S.show("glyphs", P + UP, { tx = "o", c = Color3.fromRGB(180, 220, 255), n = 6, mode = "rise" })
			end },
			{ 0.9, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.show("label", P + UP * 5, { tx = "SLURP!", c = cO, size = 1.2 })
				S.hit(me, P, 4, 4 * k, { knock = 0, stun = 0.9, slow = 2, fx = item.fx, bag = rec })
				S.anim(0.3, function(a)
					st.open = 3 - 1.6 * a
				end)
				st.chew = 1
			end },
			{ 1.4, function()
				S.say(P + UP * 5, "CHE SAPORE STRANO...", cO, 0.7)
				S.warn(P, 4.5, 0.75, c)
			end },
			{ 2.15, function()
				st.chew = 0
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.anim(0.15, function(a)
					st.open = 1.4 + 2.2 * a
				end)
				S.show("label", P + UP * 6, { tx = "PTUH!", c = cW, size = 1.4 })
				S.say(P + UP * 4, "NON E' MANGIME!", cO, 0.8)
				S.show("glyphs", P + UP * 2, { tx = "o", c = Color3.fromRGB(180, 220, 255), n = 10, mode = "burst" })
				S.hit(me, P, 4.5, 8 * k, { knock = 22, up = 32, fx = item.fx, bag = rec })
			end },
			{ 2.5, function()
				S.anim(0.5, function(a)
					st.y = -4 * a
				end)
			end },
			{ 3.0, function()
				rec.koiBusy = nil
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 34,
				pause = 0.6,
				next = G.now() + 0.6,
				fn = function(me, t)
					return gulp(me, t, rec)
				end,
			}
		end,
	}
end
