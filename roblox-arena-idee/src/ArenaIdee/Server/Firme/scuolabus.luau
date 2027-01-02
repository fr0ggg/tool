-- SCUOLABUS (stella D, cavalcatura): lo scuolabus inchioda di traverso davanti al nemico ("FERMATA!"),
-- suona la campanella (DRIIIN!) e dal finestrino volano tre zaini pieni di libri, uno dopo l'altro, ognuno
-- col suo cerchio d'avviso: "COMPITI!". Poi dal fianco scatta il braccio col cartello rosso: la riga del
-- suo giro si accende e "STOP!", il cartello si apre come uno schiaffo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YELLOW = Color3.fromRGB(255, 200, 30)
	local RED = Color3.fromRGB(220, 30, 30)
	local PACKS = { Color3.fromRGB(60, 120, 230), Color3.fromRGB(230, 80, 150), Color3.fromRGB(80, 190, 90) }

	local function stop(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, YELLOW)
		local h = math.clamp(me.height or 6, 3, 14)
		local half = math.clamp((me.radius or 3) * 0.5, 1.5, 5)
		S.hold(me, 4.6)
		-- di traverso: il fianco destro guarda il nemico
		local side = G.flatDir(me.pos, G.pos(t))
		me.facing = Vector3.new(side.Z, 0, -side.X)
		S.fx("dash", { model = model, c = Color3.fromRGB(230, 230, 230) })
		S.show("smoke", me.pos, { c = Color3.fromRGB(220, 220, 220), n = 6, r = 2 })
		S.say(model, "FERMATA!", c, 0.9)
		S.seq({ { 0.4, function()
			if me.alive then
				S.show("label", me.pos + UP * (h + 2), { tx = "DRIIIN!", c = c })
			end
		end } })
		-- 1) tre zaini lanciati dal finestrino
		for i = 1, 3 do
			S.seq({ { 0.5 + i * 0.5, function()
				if not (me.alive and t.alive and S.alive(rec)) then
					return
				end
				local land = S.ground(G.pos(t))
				local from = me.pos + side * half + UP * (h * 0.7)
				S.warn(land, 2.4, 0.6, PACKS[i])
				local pack = S.part({ size = Vector3.new(1.4, 1.6, 0.8), color = PACKS[i], life = 1.6 })
				local flap = S.part({ size = Vector3.new(1.4, 0.5, 0.9), color = PACKS[(i % 3) + 1], life = 1.6 })
				S.anim(0.6, function(a)
					if pack.Parent then
						local p = from:Lerp(land + UP, a) + UP * (6 * 4 * a * (1 - a))
						local cf = CFrame.lookAt(p, p + side) * CFrame.Angles(a * 8, 0, 0)
						pack.CFrame = cf
						flap.CFrame = cf * CFrame.new(0, 0.7, 0)
					end
				end, function()
					S.show("props", land + UP, { mode = "box", c = Color3.fromRGB(240, 240, 230), c2 = PACKS[i], n = 5, r = 3, size = 0.5 })
					S.fade(pack, 0.4)
					S.fade(flap, 0.4)
					if me.alive and S.alive(rec) then
						if i == 2 then
							S.say(land + UP * 3, "COMPITI!", PACKS[i], 0.7)
						end
						S.hit(me, land, 2.4, 3 * k, { knock = 12, fx = item.fx, bag = rec })
					end
				end)
			end } })
		end
		-- 2) il braccio col cartello STOP: si apre ruotando di 90 gradi verso il nemico
		S.seq({ { 2.4, function()
			if not (me.alive and S.alive(rec)) then
				return
			end
			local back = -me.facing
			local hinge = me.pos + side * half + UP * (h * 0.5) + back * (half * 0.6)
			local len = 9
			local arm = S.part({ size = Vector3.new(0.3, 0.3, len), color = Color3.fromRGB(60, 60, 60), mat = "Metal", life = 2.2 })
			local sign = S.part({ shape = "Cylinder", size = Vector3.new(0.25, 3, 3), color = RED, life = 2.2 })
			local mid = hinge + side * (len * 0.6)
			for j = 1, 3 do
				S.warn(S.ground(hinge + side * (len * j / 3)), 2.3, 0.7, RED)
			end
			S.show("bubble", sign, { tx = "STOP", c = RED })
			local function place(ang)
				local dirArm = (back * math.cos(ang) + side * math.sin(ang)).Unit
				arm.CFrame = CFrame.lookAt(hinge + dirArm * (len / 2), hinge + dirArm * len)
				sign.CFrame = CFrame.lookAt(hinge + dirArm * len, hinge + dirArm * (len + 1))
			end
			place(0)
			G.after(0.7, function()
				S.anim(0.15, function(a)
					if arm.Parent then
						place(math.pi / 2 * S.ease.back(a))
					end
				end, function()
					if me.alive and S.alive(rec) then
						S.show("label", mid + UP * 4, { tx = "STOP!", c = RED, size = 1.3 })
						S.line(me, hinge, hinge + side * len, 2.3, 9 * k, { knock = 60, up = 20, stun = 0.4, fx = item.fx, bag = rec })
					end
					G.after(1, function()
						S.fade(arm, 0.3)
						S.fade(sign, 0.3)
					end, "scuolabus")
				end)
			end, "scuolabus")
		end } })
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 8,
				range = 22,
				pause = 4.2,
				fn = function(me, t)
					return stop(me, t, rec)
				end,
			}
		end,
	}
end
