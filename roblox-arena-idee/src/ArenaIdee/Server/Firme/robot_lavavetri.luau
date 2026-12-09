-- ROBOT LAVAVETRI (stella N, summon): il drone ronza e spruzza detergente come sempre. Ogni tanto vede una
-- macchia: dietro al nemico compare una VETRATA e il drone ci cala sopra il suo robottino quadrato col filo
-- di sicurezza. "PLOP!", ventosa, e giu' a zig-zag spruzzando (cerchio azzurro). Arrivato in fondo
-- "OPS!" scivola... e il filo lo riporta su come uno yo-yo, passando dritto sul nemico: "BOING!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GLASS = Color3.fromRGB(190, 230, 255)
	local MIST = Color3.fromRGB(120, 210, 255)
	local CORD = Color3.fromRGB(255, 200, 40)

	local function wipe(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cW = item.colors[1] or Color3.fromRGB(245, 245, 250)
		local cA = item.colors[2] or MIST
		local c = G.fxColor(item.fx, MIST)
		S.hold(me, 2.9)
		local E = S.ground(G.pos(t))
		local d = G.flatDir(me.pos, E)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local C = E + d * 2.6 + UP * 4
		local pane = S.part({ size = Vector3.new(6, 7, 0.2), color = GLASS, mat = "Glass", transp = 0.6, life = 3, cf = CFrame.lookAt(C, C - d) })
		local frame = S.part({ size = Vector3.new(6.4, 0.3, 0.4), color = cA, life = 3, cf = CFrame.lookAt(C + UP * 3.6, C + UP * 3.6 - d) })
		local bot = S.part({ size = Vector3.new(1.6, 1.6, 0.5), color = cW, life = 3 })
		local led = S.part({ shape = "Ball", size = Vector3.new(0.35, 0.35, 0.35), color = cA, neon = true, life = 3 })
		local cord = S.part({ size = Vector3.new(0.12, 0.12, 1), color = CORD, neon = true, life = 3 })
		local st = { p = S.cf(model).Position }
		S.loop(function(dt, tt)
			if not (bot.Parent and model.Parent) then
				S.remove(bot)
				S.remove(led)
				S.remove(cord)
				return false
			end
			local a = S.cf(model).Position
			bot.CFrame = CFrame.lookAt(st.p, st.p - d) * CFrame.Angles(0, 0, tt * 2)
			led.CFrame = bot.CFrame * CFrame.new(0, 0, -0.3)
			local len = math.max(0.2, (st.p - a).Magnitude)
			cord.Size = Vector3.new(0.12, 0.12, len)
			cord.CFrame = CFrame.lookAt((a + st.p) / 2, st.p)
			return true
		end, 3)
		S.say(model, "MACCHIA!", cA, 0.6)
		S.warn(E, 3, 0.6, c)
		local front = C - d * 0.4
		local from = st.p
		S.anim(0.4, function(a)
			st.p = from:Lerp(front + UP * 3, S.ease.out(a))
		end, function()
			S.show("label", front + UP * 4.5, { tx = "PLOP!", c = cW, size = 0.8 })
		end)
		-- zig-zag giu' per la vetrata, spruzzando
		G.after(0.5, function()
			if not (me.alive and bot.Parent) then
				return
			end
			S.anim(1.2, function(a)
				local row = math.floor(a * 4)
				local f = a * 4 - row
				local x = (row % 2 == 0) and (-2.2 + 4.4 * f) or (2.2 - 4.4 * f)
				st.p = front + side * x + UP * (3 - a * 5)
			end)
		end, "lavavetri zigzag")
		for n = 1, 2 do
			G.after(0.65 + (n - 1) * 0.5, function()
				if not (me.alive and S.alive(rec) and bot.Parent) then
					return
				end
				S.fx("cone", { c = c, dir = -d, from = st.p, range = 4 })
				S.show("label", E + UP * 5, { tx = "SPRUZZ!", c = c, size = 0.7 })
				S.hit(me, E, 3, 2 * k, { knock = 0, slow = 1, fx = item.fx, bag = rec })
			end, "lavavetri spruzzo")
		end
		-- scivola: lo yo-yo passa sul nemico
		local T
		G.after(1.3, function()
			if not (me.alive and S.alive(rec)) then
				return
			end
			T = S.ground(t.alive and G.pos(t) or E)
			S.warn(T, 3, 0.6, CORD)
		end, "lavavetri avviso")
		G.after(1.75, function()
			if bot.Parent then
				S.say(bot, "OPS!", cW, 0.4)
			end
		end, "lavavetri ops")
		G.after(1.9, function()
			if not (me.alive and S.alive(rec) and T and bot.Parent) then
				return
			end
			local p0, p1, p2 = st.p, T + UP * 1.2, S.cf(model).Position
			local seen, last = {}, p0
			S.anim(0.4, function(a)
				local q = p0 * ((1 - a) * (1 - a)) + (p1 + (p1 - (p0 + p2) / 2)) * (2 * (1 - a) * a) + p2 * (a * a)
				st.p = q
				local hits = S.sweep(me, last, q, 2.4, 8 * k, { knock = 20, up = 22, fx = item.fx, bag = rec }, seen)
				for h = 1, #hits do
					S.show("label", G.pos(hits[h]) + UP * 5, { tx = "BOING!", c = CORD, size = 1.2 })
				end
				last = q
			end, function()
				S.remove(bot, 0.3)
				S.remove(led, 0.3)
				S.remove(cord, 0.3)
			end)
		end, "lavavetri yoyo")
		G.after(2.4, function()
			S.show("sparkle", C, { c = GLASS, n = 10 })
			S.say(C + UP * 4, "VETRO SPLENDENTE!", cA, 0.6)
			S.fade(pane, 0.4)
			S.fade(frame, 0.4)
		end, "lavavetri fine")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 6,
				range = 30,
				pause = 2.9,
				fn = function(me, t)
					return wipe(me, t, rec)
				end,
			}
		end,
	}
end
