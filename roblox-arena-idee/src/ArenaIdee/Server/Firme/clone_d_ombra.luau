-- CLONE D'OMBRA (stella G, evocazione): le due copie d'ombra menano come sempre, ma a turno una fa "SSSH..."
-- e si scioglie nel pavimento: una pozza nera scivola fino a dietro il nemico. Li' l'ombra si rialza come
-- una sagoma piatta altissima con due occhi bianchi ("TI HO VISTO!"), a terra si accende la striscia dove
-- cadra'... e la sagoma crolla in avanti di piatto sul nemico: "SPLAT!". Poi torna una copia normale.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local EYE = Color3.fromRGB(245, 245, 255)

	local function topple(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local black = item.colors[2] or Color3.fromRGB(15, 10, 25)
		local fxc = G.fxColor(item.fx, Color3.fromRGB(110, 60, 170))
		S.hold(me, 2.4)
		local from = me.pos
		local hgt = S.height(model)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(from, P)
		local B = S.ground(P + d * 2.5)
		local H = 8
		S.say(model, "SSSH...", fxc, 0.6)
		local pool = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 3, 3), color = black, life = 2.4, cf = CFrame.new(from + UP * 0.05) * CFrame.Angles(0, 0, math.pi / 2) })
		-- si scioglie e scivola dietro il nemico
		S.anim(0.3, function(a)
			if me.alive then
				me.hover = -hgt * a
			end
		end)
		G.after(0.3, function()
			if not me.alive then
				return
			end
			S.anim(0.4, function(a)
				local p = from:Lerp(B, a)
				if pool.Parent then
					pool.CFrame = CFrame.new(p + UP * 0.05) * CFrame.Angles(0, 0, math.pi / 2)
				end
				if me.alive then
					me.pos = S.ground(p)
				end
			end)
		end, "ombra scivola")
		-- avviso: la striscia dove cadra' la sagoma
		G.after(0.4, function()
			if me.alive and S.alive(rec) then
				S.warn(S.ground(B - d * 2), 2.8, 0.95, fxc)
				S.warn(S.ground(B - d * 5.5), 2.8, 0.95, fxc)
			end
		end, "ombra avviso")
		local slab = S.part({ size = Vector3.new(4.5, H, 0.3), color = black, life = 2.4, cf = CFrame.new(B - UP * 20) })
		local eyes = { S.part({ size = Vector3.new(0.8, 0.4, 0.1), color = EYE, neon = true, life = 2.4, cf = CFrame.new(B - UP * 20) }),
			S.part({ size = Vector3.new(0.8, 0.4, 0.1), color = EYE, neon = true, life = 2.4, cf = CFrame.new(B - UP * 20) }) }
		local pivot = S.face(B, -d)
		local function put(rise, ang)
			local cf = pivot * CFrame.new(0, -H * (1 - rise), 0) * CFrame.Angles(-ang, 0, 0)
			slab.CFrame = cf * CFrame.new(0, H / 2, 0)
			eyes[1].CFrame = cf * CFrame.new(-0.8, H * 0.82, -0.2)
			eyes[2].CFrame = cf * CFrame.new(0.8, H * 0.82, -0.2)
		end
		G.after(0.75, function()
			if not (me.alive and S.alive(rec)) then
				return
			end
			S.remove(pool)
			S.anim(0.3, function(a)
				if slab.Parent then
					put(S.ease.out(a), 0)
				end
			end)
			S.say(B + UP * (H + 1), "TI HO VISTO!", EYE, 0.6)
		end, "ombra si alza")
		G.after(1.15, function()
			if not (me.alive and S.alive(rec)) then
				return
			end
			S.anim(0.22, function(a)
				if slab.Parent then
					put(1, a * a * math.pi / 2)
				end
			end, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("label", B - d * 4 + UP * 3, { tx = "SPLAT!", c = fxc, size = 1.3 })
				S.show("smoke", B - d * 4, { c = black, n = 8, r = 3 })
				S.shake(B - d * 4, 1)
				S.sweep(me, B, S.ground(B - d * H), 2.8, 10 * k, { knock = 20, stun = 0.7, fx = item.fx, bag = rec }, {})
				S.fade(slab, 0.6)
				S.fade(eyes[1], 0.3)
				S.fade(eyes[2], 0.3)
			end)
		end, "ombra crolla")
		G.after(1.6, function()
			if not me.alive then
				return
			end
			S.anim(0.3, function(a)
				if me.alive then
					me.hover = -hgt * (1 - a)
				end
			end, function()
				if me.alive then
					me.hover = 0
					S.say(model, "EH EH.", fxc, 0.6)
				end
			end)
		end, "ombra torna")
		return true
	end

	local n = 0
	return {
		onUnit = function(u, rec)
			n = n + 1
			u.special = { every = 7, range = 28, pause = 2, next = G.now() + ((n % 2 == 1) and 0.3 or 3.8), fn = function(me, t)
				return topple(me, t, rec)
			end }
		end,
	}
end
