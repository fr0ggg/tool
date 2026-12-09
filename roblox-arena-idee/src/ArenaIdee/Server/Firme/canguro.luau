-- CANGURO (stella C): il canguro appoggia la coda a terra come una molla e rimbalza verso il nemico
-- "BOING! BOING!" (tre balzi sempre piu' alti, cerchio arancio dove arrivera'). Arrivato, si regge
-- sulla coda e sferra un DOPPIO CALCIO con le zampe di dietro: il primo sbilancia, il secondo
-- scaraventa via. Poi dal marsupio salta fuori il cucciolo con due guantoni rossi: "PAF! PAF!" (cerchio
-- piccolo sotto il nemico), due diretti, e torna di corsa nel marsupio.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ARANCIO = Color3.fromRGB(240, 150, 60)
	local GUANTO = Color3.fromRGB(220, 30, 40)

	local function joey(me, t, rec, k, c)
		local model = me.model
		if not (me.alive and model.Parent and t.alive and S.alive(rec)) then
			return
		end
		local h = S.height(model)
		local pouch = me.pos + me.facing * (h * 0.25) + UP * (h * 0.45)
		local tp = S.ground(G.pos(t))
		local dir = G.flatDir(pouch, tp)
		local stand = tp - dir * 2
		S.warn(tp, 2.5, 0.9, GUANTO)
		local cub = S.prop("quad", "kangaroo", { rec.item.colors[1], rec.item.colors[2] }, math.max(1.2, h * 0.35))
		S.place(cub, CFrame.lookAt(pouch, pouch + dir))
		local gl = {}
		for i = 1, 2 do
			gl[i] = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), pos = pouch, color = GUANTO, life = 2.4 })
		end
		local jab = { 0, 0 }
		-- i guantoni seguono il cucciolo (e scattano avanti quando colpisce)
		S.loop(function()
			if not (cub.Parent and gl[1].Parent) then
				return false
			end
			local cf = S.cf(cub)
			for i = 1, 2 do
				gl[i].CFrame = cf * CFrame.new((i == 1) and -0.45 or 0.45, 0.7, -0.5 - jab[i] * 1.4)
			end
		end, 2.5)
		S.say(cub, "PAF! PAF!", GUANTO, 0.8)
		S.fly(cub, pouch, stand, 0.5, 3)
		for i = 1, 2 do
			G.after(0.75 + (i - 1) * 0.25, function()
				if not (me.alive and S.alive(rec) and cub.Parent) then
					return
				end
				S.anim(0.2, function(a)
					jab[i] = math.sin(a * math.pi)
				end)
				local n = S.hit(me, tp, 2.5, 3 * k, { knock = (i == 2) and 35 or 8, bag = rec })
				if n > 0 and i == 2 then
					S.show("label", tp + UP * 4, { tx = "K.O.!", c = c })
				end
			end, "diretto")
		end
		-- torna nel marsupio
		G.after(1.4, function()
			if not cub.Parent then
				return
			end
			local back = me.alive and (me.pos + me.facing * (h * 0.25) + UP * (h * 0.45)) or stand
			S.fly(cub, stand, back, 0.45, 3, function()
				cub:Destroy()
			end)
		end, "cucciolo torna")
		S.remove(cub, 2.5)
	end

	local function kick(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, ARANCIO)
		S.hold(me, 3.6)
		local home = me.pos
		local tp = S.ground(G.pos(t))
		local fwd = G.flatDir(home, tp)
		me.facing = fwd
		local land = S.ground(tp - fwd * 3)
		local R = 3.5 * math.max(1, item.size or 1)

		-- 1) la coda fa da molla: tre balzi sempre piu' alti
		S.pose(model, "Tail", CFrame.Angles(math.rad(35), 0, 0), 0.2)
		S.say(model, "BOING! BOING!", c, 1)
		S.warn(tp, R, 1.3, c)
		S.anim(1, function(a)
			if me.alive then
				me.pos = S.ground(home:Lerp(land, a))
				local hop = math.abs(math.sin(a * math.pi * 3))
				me.hover = hop * (2 + a * 4)
			end
		end)
		for i = 1, 3 do
			G.after((i - 1) / 3, function()
				if me.alive then
					S.fx("jump", { c = c, pos = me.pos })
				end
			end, "molla")
		end

		S.seq({
			-- 2) doppio calcio
			{ 1.1, function()
				if not (me.alive and model.Parent) then
					return
				end
				me.hover = 0.6
				S.pose(model, "LegBL", CFrame.Angles(math.rad(-80), 0, 0), 0.1)
				S.pose(model, "LegBR", CFrame.Angles(math.rad(-80), 0, 0), 0.1)
			end },
			{ 1.3, function()
				if me.alive and S.alive(rec) then
					S.fx("swing", { c = c, model = model, reach = 4, arc = 90 })
					S.hit(me, tp, R, 6 * k, { knock = 8, fx = item.fx, bag = rec })
					S.pose(model, "LegBL", CFrame.new(), 0.1)
					S.pose(model, "LegBR", CFrame.new(), 0.1)
				end
			end },
			{ 1.5, function()
				if me.alive and S.alive(rec) then
					S.pose(model, "LegBL", CFrame.Angles(math.rad(-90), 0, 0), 0.08)
					S.pose(model, "LegBR", CFrame.Angles(math.rad(-90), 0, 0), 0.08)
					local n = S.hit(me, tp, R, 7 * k, { knock = 55, up = 25, fx = item.fx, bag = rec })
					S.fx("blast", { c = c, pos = tp + UP, r = R })
					if n > 0 then
						S.show("label", tp + UP * 5, { tx = "SBAM!", c = c })
					end
				end
			end },
			-- 3) il cucciolo pugile esce dal marsupio
			{ 1.8, function()
				if model.Parent then
					S.pose(model, "LegBL", CFrame.new(), 0.25)
					S.pose(model, "LegBR", CFrame.new(), 0.25)
					S.pose(model, "Tail", CFrame.new(), 0.3)
					me.hover = 0
				end
				joey(me, t, rec, k, c)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 24,
				pause = 3.4,
				fn = function(me, t)
					return kick(me, t, rec)
				end,
			}
		end,
	}
end
