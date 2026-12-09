-- GONDOLA (stella H, cavalcatura): la gondola carica e travolge come sempre. Ogni tanto si ferma, il remo
-- lungo si tuffa a poppa e pesca una grossa bolla d'acqua con dentro un cuore rosa ("UN BACIO D'ACQUA!").
-- Sotto il nemico si accende un cerchio rosa; il remo scatta e lancia la bolla a parabola: "SPLASH!",
-- chi e' preso resta fradicio, innamorato per un attimo e rallentato da una pozza rosa.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 120, 180)
	local WATER = Color3.fromRGB(90, 170, 255)
	local OAR = Color3.fromRGB(70, 45, 25)

	local function kiss(me, t, rec)
		local model = me.model
		if me.busy or not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local pink = G.fxColor(item.fx, PINK)
		local h = S.height(model)
		me.busy = true
		S.hold(me, 2.4)
		me.facing = G.flatDir(me.pos, G.pos(t))
		S.say(model, "UN BACIO D'ACQUA!", pink, 1)
		-- il remo: perno a poppa, angolo che cambia nel tempo
		local oar = S.part({ size = Vector3.new(0.35, 0.35, 7), color = item.colors[3] or OAR, mat = "Wood", life = 2.6 })
		local ang = -0.2
		local function oarTip()
			local base = S.cf(model) * CFrame.new(0, h * 0.7, 2.2) * CFrame.Angles(ang, 0, 0)
			return base, base * CFrame.new(0, 0, 3.5)
		end
		local running = true
		S.loop(function()
			if not (running and oar.Parent and model.Parent) then
				return false
			end
			local base, tip = oarTip()
			oar.CFrame = CFrame.new((base.Position + tip.Position) / 2, tip.Position)
			return true
		end, 2.6)
		-- si tuffa in acqua
		S.anim(0.4, function(a)
			ang = -0.2 - 0.7 * S.ease.out(a)
		end)
		S.show("ring", G.pos(me) + UP * 0.3, { c = WATER, r = 4, dur = 0.4 })
		G.after(0.45, function()
			if not (me.alive and t.alive and S.alive(rec) and model.Parent) then
				me.busy = nil
				running = false
				return
			end
			local P = S.ground(G.pos(t))
			S.warn(P, 4, 0.9, pink)
			S.show("spot", P, { c = pink, r = 3, dur = 0.9 })
			local blob = S.part({ shape = "Ball", size = Vector3.new(2.6, 2.6, 2.6), color = WATER, transp = 0.35, mat = "Glass", life = 1.6 })
			local heart = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = pink, neon = true, life = 1.6 })
			-- il remo si alza e porta su la bolla
			S.anim(0.35, function(a)
				ang = -0.9 + 1.9 * S.ease.back(a)
				local _, tip = oarTip()
				if blob.Parent then
					blob.CFrame = CFrame.new(tip.Position + UP * 0.8)
					heart.CFrame = blob.CFrame
				end
			end, function()
				if not blob.Parent then
					return
				end
				local from = blob.Position
				S.anim(0.55, function(a)
					local p = from:Lerp(P + UP * 1.2, a) + UP * (9 * 4 * a * (1 - a))
					if blob.Parent then
						blob.CFrame = CFrame.new(p)
						heart.CFrame = CFrame.new(p) * CFrame.Angles(0, a * 8, 0)
					end
				end, function()
					S.remove(blob)
					S.remove(heart)
					running = false
					if not S.alive(rec) then
						return
					end
					S.fx("geyser", { pos = P, r = 3, c = WATER })
					S.show("label", P + UP * 5, { tx = "SPLASH!", c = WATER, size = 1 })
					S.show("confetti", P + UP * 2, { c = pink, c2 = WATER, n = 10 })
					local _, list = S.hit(me, P, 4, 8 * k, { knock = 10, slow = 2, fx = item.fx, bag = rec })
					for i = 1, #(list or {}) do
						S.status(list[i].u, "charm", 1.5, 1, me)
					end
					local puddle = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 7, 7), cf = CFrame.new(P + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2), color = pink, transp = 0.4, life = 2.2 })
					S.fade(puddle, 2)
				end)
			end)
		end, "gondola")
		G.after(2.2, function()
			if model.Parent then
				S.say(model, "CHE ROMANTICO...", pink, 0.7)
			end
			me.busy = nil
		end, "gondola")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 38,
				pause = 2.2,
				next = G.now() + 0.6,
				fn = function(me, t)
					return kiss(me, t, rec)
				end,
			}
		end,
	}
end
