-- CACCIA STELLARE (stella L, mount): il caccia bianco e rosso vola e spara laser come sempre. Ogni tanto si
-- abbassa e fa un PASSAGGIO SUPERSONICO lungo una striscia accesa che passa sopra il nemico, con il cono di
-- vapore bianco attorno. Ma e' cosi' veloce che passa in silenzio: il nemico si guarda attorno, "...?". Il
-- suono arriva solo dopo, in ritardo (il cerchio avvisa): "...BANG!", e il botto lo scaraventa via.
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
		S.hold(me, 2.6)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(me.pos, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local A = P - d * 16
		local B = P + d * 16
		local p0 = me.pos
		local h0 = me.hover or 0
		S.say(me.model, "SUPERSONICO!", c, 0.7)
		-- la rotta si accende per terra e il cerchio sul nemico avvisa del botto che arrivera'
		bar(S.ground(A) + UP * 0.08, S.ground(B) + UP * 0.08, 1.6, c, 0.5, 2)
		S.warn(P, 5, 1.6, c)
		S.anim(0.4, function(a)
			if me.alive then
				me.pos = p0:Lerp(A, a)
				me.hover = h0 + (3 - h0) * a
				me.facing = d
			end
		end)
		-- il cono di vapore: tre anelli bianchi attorno al caccia durante il passaggio
		local rings = {}
		for i = 1, 3 do
			rings[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 2 + i * 1.6, 2 + i * 1.6), color = cW, transp = 0.45 + i * 0.12, life = 1.5, shadow = false })
			rings[i].Transparency = 1
		end
		G.after(0.45, function()
			if not (me.alive and S.alive(rec)) then
				return
			end
			for i = 1, 3 do
				rings[i].Transparency = 0.45 + i * 0.12
			end
			S.anim(0.3, function(a)
				if me.alive then
					me.pos = A:Lerp(B, a)
					local q = me.pos + UP * (me.hover or 3) + UP * 1.5
					for i = 1, 3 do
						if rings[i].Parent then
							rings[i].CFrame = CFrame.lookAt(q - d * (i * 1.1), q - d * (i * 1.1) + d) * CFrame.Angles(0, math.pi / 2, 0)
						end
					end
				end
			end, function()
				for i = 1, 3 do
					S.fade(rings[i], 0.3)
				end
			end)
		end, "caccia stellare passaggio")
		G.after(0.65, function()
			-- e' passato... in silenzio
			S.show("label", P + UP * 6, { tx = "...?", c = cW, size = 0.9 })
			S.show("glyphs", P + UP * 3, { tx = "?", c = cW, n = 3, mode = "orbit", r = 2 })
		end, "caccia stellare silenzio")
		G.after(1.6, function()
			me.hover = h0
			if not (me.alive and S.alive(rec)) then
				return
			end
			S.show("label", P + UP * 7, { tx = "...BANG!", c = c, size = 1.5 })
			S.show("ring", P + UP, { c = cW, n = 3, r = 7 })
			S.show("shake", P, { r = 18, size = 0.6 })
			S.fx("nova", { c = cW, pos = P + UP, r = 5 })
			S.hit(me, P, 5, 10 * k, { knock = 24, up = 10, fx = item.fx, bag = rec })
			S.hit(me, P, 2.5, 3 * k, { knock = 6, stun = 0.5, fx = item.fx, bag = rec })
		end, "caccia stellare botto")
		G.after(2.6, function()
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
