-- CACCIA STELLARE (stella L, mount): il caccia bianco e rosso vola e spara laser come sempre. Ogni tanto
-- sale di quota sopra il nemico e scrive in cielo la sua FIRMA STELLARE: cinque tratti di scia al neon che
-- disegnano una stella a cinque punte, mentre per terra si accende la sua ombra (l'avviso). Finita la
-- firma, "TIMBRO!": la stella di luce cade giu' di piatto, si schianta sul nemico in una pioggia di
-- scintille e resta per terra a sfrigolare un attimo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(240, 240, 250)
	local RED = Color3.fromRGB(255, 50, 70)
	local H = 16

	local function bar(a, b, w, c, transp, life)
		return S.part({ size = Vector3.new(w, 0.3, (b - a).Magnitude + w), cf = CFrame.lookAt((a + b) / 2, b), color = c, neon = true, transp = transp, life = life, shadow = false })
	end

	local function sign(me, t, rec)
		if me.firma or not (me.alive and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cW = item.colors[1] or WHITE
		local c = G.fxColor(item.fx, item.colors[2] or RED)
		me.firma = true
		me.dash = nil
		S.hold(me, 2.4)
		local P = S.ground(G.pos(t))
		local R = 6.5
		local a0 = math.random() * math.pi * 2
		local V = {}
		for j = 0, 5 do
			local a = a0 + j * math.pi * 4 / 5
			V[j + 1] = P + Vector3.new(math.cos(a), 0, math.sin(a)) * R
		end
		S.say(me.model, "FIRMA STELLARE!", c, 0.7)
		local p0 = me.pos
		local h0 = me.hover or 0
		S.anim(0.35, function(a)
			if me.alive then
				me.pos = p0:Lerp(V[1], a)
				me.hover = h0 + (H - h0) * a
			end
		end)
		S.warn(P, R, 1.3, c)
		local air = {}
		for j = 1, 5 do
			G.after(0.35 + (j - 1) * 0.16, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				local A, B = V[j], V[j + 1]
				local seg = B - A
				me.facing = Vector3.new(seg.X, 0, seg.Z).Unit
				S.anim(0.16, function(a)
					if me.alive then
						me.pos = A:Lerp(B, a)
					end
				end)
				air[j] = bar(A + UP * (H + 1), B + UP * (H + 1), 0.6, c, 0, 1.9)
				bar(A + UP * 0.08, B + UP * 0.08, 1.2, c, 0.6, 1.2)
			end, "caccia stellare tratto")
		end
		G.after(1.2, function()
			if not (me.alive and S.alive(rec)) then
				return
			end
			S.say(me.model, "TIMBRO!", cW, 0.6)
			local starts = {}
			for j = 1, 5 do
				if air[j] and air[j].Parent then
					starts[j] = air[j].CFrame
				end
			end
			S.anim(0.25, function(a)
				for j = 1, 5 do
					if starts[j] and air[j].Parent then
						air[j].CFrame = starts[j] - UP * ((H + 0.8) * a * a)
					end
				end
			end)
		end, "caccia stellare caduta")
		G.after(1.45, function()
			me.hover = h0
			if not (me.alive and S.alive(rec)) then
				return
			end
			S.show("label", P + UP * 7, { tx = "SCHIANTO STELLARE!", c = c, size = 1.3 })
			S.show("firework", P, { c = c, c2 = cW, n = 4 })
			S.fx("nova", { c = c, pos = P + UP, r = R })
			S.hit(me, P, R, 10 * k, { knock = 20, up = 12, fx = item.fx, bag = rec })
			S.hit(me, P, 2.5, 3 * k, { knock = 6, stun = 0.5, fx = item.fx, bag = rec })
			for j = 1, 5 do
				if air[j] and air[j].Parent then
					S.fade(air[j], 0.4)
				end
			end
		end, "caccia stellare schianto")
		G.after(2.4, function()
			me.firma = nil
		end, "caccia stellare fine")
		return true
	end

	return {
		spec = { atk = "fly" },
		onUnit = function(u, rec)
			u.special = { every = 7, range = 45, pause = 2.4, next = G.now() + 0.4, fn = function(me, t)
				return sign(me, t, rec)
			end }
		end,
	}
end
