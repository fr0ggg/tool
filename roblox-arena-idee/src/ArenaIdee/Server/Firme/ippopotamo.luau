-- IPPOPOTAMO (stella C): l'ippopotamo si pianta e spalanca la bocca enorme (la mascella si alza, dentro
-- si vedono lingua rosa e due zanne) in un MEGA SBADIGLIO "AAAAUUUMMM...": davanti a lui si apre un
-- cerchio grigio e strisce di vento corrono verso la bocca, risucchiando i nemici vicini nel cerchio.
-- Poi chiude la bocca "GLOM!", salta su con tutto il suo peso e ci si siede sopra: "TONF!" (scossa,
-- stordisce). Resta seduto un attimo con le zampe all'aria: "MMH, COMODO."
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ROSA = Color3.fromRGB(240, 130, 150)
	local GOLA = Color3.fromRGB(120, 30, 45)
	local AVORIO = Color3.fromRGB(250, 245, 225)
	local VENTO = Color3.fromRGB(225, 235, 245)

	local function yawn(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, Color3.fromRGB(150, 150, 165))
		S.hold(me, 3.4)
		local home = me.pos
		local tp = G.pos(t)
		local fwd = G.flatDir(home, tp)
		me.facing = fwd
		local h = S.height(model)
		local R = math.clamp(5 * (item.size or 1), 4.5, 8)
		local seat = S.ground(home + fwd * (h * 1.2 + R * 0.6))

		-- 1) la bocca: interno, zanne e mascella di sopra che si alza (tutti seguono il modello)
		local mw = h * 0.7
		local mz = -h * 0.85
		local made = {}
		made[1] = S.lid(model, { size = Vector3.new(mw, 0.15, h * 0.45), pos = Vector3.new(0, h * 0.42, mz), color = GOLA })
		made[2] = S.lid(model, { size = Vector3.new(mw * 0.5, 0.18, h * 0.3), pos = Vector3.new(0, h * 0.46, mz - h * 0.02), color = ROSA })
		made[3] = S.lid(model, { size = Vector3.new(0.25, h * 0.25, 0.25), pos = Vector3.new(mw * 0.38, h * 0.55, mz - h * 0.18), color = AVORIO })
		made[4] = S.lid(model, { size = Vector3.new(0.25, h * 0.25, 0.25), pos = Vector3.new(-mw * 0.38, h * 0.55, mz - h * 0.18), color = AVORIO })
		local jaw = S.lid(model, { size = Vector3.new(mw * 1.05, h * 0.18, h * 0.5), pos = Vector3.new(0, h * 0.55, mz), hinge = Vector3.new(0, 0, h * 0.25), color = item.colors[1] })
		made[5] = jaw
		jaw:open(0.6, 75)
		S.say(model, "AAAAUUUMMM...", VENTO, 1.4)
		S.warn(seat, R, 1.9, c)
		S.fx("vortex", { c = VENTO, pos = seat + UP, r = R + 6, time = 1.2 })

		-- 2) risucchio: strisce di vento verso la bocca e i nemici tirati nel cerchio
		local mouth = home + fwd * (h * 0.9) + UP * (h * 0.5)
		for i = 0, 3 do
			G.after(0.3 + i * 0.25, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				for j = 1, 2 do
					local a = math.random() * math.pi * 2
					local from = seat + Vector3.new(math.cos(a), 0, math.sin(a)) * (R + 8) + UP * (1 + math.random() * 2)
					local s = S.part({ size = Vector3.new(0.2, 0.2, 3), cf = CFrame.lookAt(from, mouth), color = VENTO, transp = 0.3, neon = true, life = 0.5 })
					S.anim(0.4, function(x)
						if s.Parent then
							local p = from:Lerp(mouth, x)
							s.CFrame = CFrame.lookAt(p, mouth)
						end
					end)
				end
				local list = G.targets(me.team, seat, R + 14)
				for q = 1, #list do
					local o = list[q].u
					local d = seat - G.pos(o)
					local flat = Vector3.new(d.X, 0, d.Z)
					if flat.Magnitude > 1.5 then
						G.knock(o, flat.Unit * math.min(28, flat.Magnitude * 3) + UP * 6)
					end
				end
			end, "risucchio")
		end

		S.seq({
			-- 3) GLOM! chiude la bocca e salta
			{ 1.4, function()
				if not (me.alive and model.Parent) then
					return
				end
				jaw:close(0.12)
				S.say(model, "GLOM!", c, 0.5)
				local from = me.pos
				S.anim(0.5, function(a)
					if me.alive then
						me.pos = S.ground(from:Lerp(seat, a))
						me.hover = math.sin(a * math.pi) * 7
					end
				end)
				S.pose(model, "LegFL", CFrame.Angles(math.rad(-40), 0, 0), 0.3)
				S.pose(model, "LegFR", CFrame.Angles(math.rad(-40), 0, 0), 0.3)
			end },
			-- 4) TONF! si siede sopra
			{ 1.9, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				me.hover = 0
				local n = S.hit(me, seat, R, 12 * k, { stun = 1, knock = 18, up = 20, fx = item.fx, bag = rec })
				S.fx("quake", { pos = seat, r = R + 3 })
				S.fx("thud", { pos = seat, r = R })
				S.shake(seat, 0.6)
				S.show("label", seat + UP * 5, { tx = "TONF!", c = c })
				if n > 0 then
					S.show("props", seat, { c = Color3.fromRGB(140, 110, 80), mode = "ball", n = 6 })
				end
				-- seduto: zampe davanti all'aria, dietro piegate
				S.pose(model, "LegFL", CFrame.Angles(math.rad(-80), 0, 0), 0.2)
				S.pose(model, "LegFR", CFrame.Angles(math.rad(-80), 0, 0), 0.2)
				S.pose(model, "LegBL", CFrame.Angles(math.rad(60), 0, 0), 0.2)
				S.pose(model, "LegBR", CFrame.Angles(math.rad(60), 0, 0), 0.2)
			end },
			{ 2.4, function()
				if model.Parent then
					S.say(model, "MMH, COMODO.", ROSA, 1)
				end
			end },
			-- 5) si rialza, via la bocca
			{ 3.2, function()
				for i = 1, #made do
					if made[i].part.Parent then
						made[i].part:Destroy()
					end
				end
				if model.Parent then
					local legs = { "LegFL", "LegFR", "LegBL", "LegBR" }
					for i = 1, 4 do
						S.pose(model, legs[i], CFrame.new(), 0.3)
					end
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 22,
				pause = 3.2,
				fn = function(me, t)
					return yawn(me, t, rec)
				end,
			}
		end,
	}
end
