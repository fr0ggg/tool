-- ZAINO TROLLEY (stella G, cavalcatura): il trolley carica come sempre, ma ogni tanto frena e dice "APRO
-- LA ZIP...": dal trolley fino a dietro il nemico il pavimento si apre come una cerniera gigante, con i
-- dentini che spuntano uno dopo l'altro (la corsia e' l'avviso). Poi il cursore corre lungo la fila,
-- "ZIIIIP!", e la cerniera si richiude pizzicando chi c'e' sopra; in fondo "CLAC!" e lo sbalza in aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local METAL = Color3.fromRGB(175, 180, 190)
	local DARK = Color3.fromRGB(25, 25, 35)
	local TEETH = 8

	local function zip(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local blue = item.colors[1] or Color3.fromRGB(40, 90, 210)
		local orange = item.colors[2] or Color3.fromRGB(255, 140, 30)
		local fxc = G.fxColor(item.fx, orange)
		me.dash = nil
		S.hold(me, 2.2)
		local a0 = S.ground(me.pos)
		local tp = S.ground(G.pos(t))
		local d = G.flatDir(a0, tp)
		local side = Vector3.new(-d.Z, 0, d.X)
		local b0 = S.ground(tp + d * 3)
		local L = math.max(6, (b0 - a0).Magnitude)
		me.facing = d
		S.say(model, "APRO LA ZIP...", orange, 0.8)
		local mid = a0:Lerp(b0, 0.5)
		local gap = S.part({ size = Vector3.new(1.6, 0.12, L), color = DARK, life = 2.2, cf = S.face(mid + UP * 0.06, d) })
		local teeth = {}
		for i = 1, TEETH do
			local s = (i % 2 == 0) and 1 or -1
			local at = a0 + d * (L * (i - 0.5) / TEETH)
			local p = S.part({ size = Vector3.new(0.9, 0.5, 0.7), color = (i % 2 == 0) and blue or METAL, mat = "Metal", life = 2.2,
				cf = S.face(at + side * (1.3 * s) - UP * 0.5, d) })
			teeth[i] = { p = p, at = at, s = s }
			G.after(0.05 * i, function()
				if p.Parent then
					S.anim(0.12, function(a)
						p.CFrame = S.face(at + side * (1.3 * s) + UP * (0.5 * a - 0.25), d)
					end)
				end
			end, "zaino dente")
		end
		for i = 1, 4 do
			S.warn(a0:Lerp(b0, (i - 0.5) / 4), 2.4, 0.9, fxc)
		end
		G.after(0.9, function()
			if not (me.alive and S.alive(rec)) then
				return
			end
			S.show("label", mid + UP * 5, { tx = "ZIIIIP!", c = orange, size = 1.3 })
			local slider = S.part({ size = Vector3.new(2, 0.9, 1.4), color = orange, mat = "Metal", life = 1.2 })
			local tab = S.part({ size = Vector3.new(0.5, 0.2, 1.6), color = METAL, mat = "Metal", life = 1.2 })
			local seen, prev = {}, a0
			S.anim(0.35, function(a)
				local now = a0 + d * (L * a)
				local cf = S.face(now + UP * 0.45, d)
				slider.CFrame = cf
				tab.CFrame = cf * CFrame.new(0, 0.3, 1.3)
				for i = 1, TEETH do
					local th = teeth[i]
					if th.p.Parent and L * a >= (th.at - a0).Magnitude then
						th.p.CFrame = S.face(th.at + side * (0.35 * th.s) + UP * 0.25, d)
					end
				end
				if me.alive then
					S.sweep(me, prev + UP, now + UP, 2.2, 8 * k, { knock = 10, stun = 0.8, fx = item.fx, bag = rec }, seen)
				end
				prev = now
			end, function()
				S.remove(gap)
				if me.alive and S.alive(rec) then
					S.show("label", b0 + UP * 4, { tx = "CLAC!", c = blue, size = 1 })
					S.fx("thud", { pos = b0, r = 3 })
					S.hit(me, b0, 3, 4 * k, { knock = 25, up = 15, fx = item.fx, bag = rec, skip = seen })
				end
				S.fade(slider, 0.4)
				S.fade(tab, 0.4)
				for i = 1, TEETH do
					S.fade(teeth[i].p, 0.5)
				end
			end)
		end, "zaino zip")
		G.after(1.7, function()
			if me.alive and model.Parent then
				S.say(model, "COMPITI CHIUSI!", blue, 0.7)
			end
		end, "zaino")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = { every = 7, range = 28, pause = 2, next = G.now() + 0.3, fn = function(me, t)
				return zip(me, t, rec)
			end }
		end,
	}
end
