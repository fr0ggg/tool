-- SPINOSAURO (stella D, creatura): combatte come al solito, ma ogni tanto si ferma e apre sulla schiena
-- una vela a ventaglio, stecca per stecca. La vela si scalda fino a diventare rosso fuoco ("SSSS...")
-- mentre sul nemico si accende il cerchio d'avviso; poi carica lasciando una scia di vapore, spalanca
-- le fauci e le richiude sul nemico: "SNAP!". Infine la vela si richiude.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEAM = Color3.fromRGB(230, 235, 240)
	local FIRE = Color3.fromRGB(255, 70, 20)

	local function sailCharge(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, FIRE)
		local base = item.colors[2] or Color3.fromRGB(200, 60, 50)
		local h = S.height(model)
		S.hold(me, 3.2)
		local home = me.pos
		me.facing = G.flatDir(home, G.pos(t))
		-- la vela: 5 stecche che si aprono a ventaglio lungo la schiena
		local blades = {}
		for i = 1, 5 do
			local size = Vector3.new(0.18, h * 0.55, h * 0.18)
			blades[i] = S.lid(model, { size = size, pos = Vector3.new(0, h * 0.75, 0), color = base, hinge = Vector3.new(0, -size.Y / 2, 0), axis = "x" })
			blades[i].part.Material = Enum.Material.Neon
			G.after(i * 0.08, function()
				blades[i]:open(0.35, (i - 3) * 22)
			end, "vela")
		end
		S.say(model, "SSSS...", c, 1)
		-- si scalda: da colore di base a rosso fuoco
		S.anim(1, function(a)
			for i = 1, #blades do
				if blades[i].part.Parent then
					blades[i].part.Color = base:Lerp(c, a)
				end
			end
		end)
		local lock = nil
		S.seq({
			{ 0.8, function()
				if not (me.alive and t.alive) then
					return
				end
				lock = S.ground(G.pos(t))
				me.facing = G.flatDir(me.pos, lock)
				S.warn(lock, 4.5, 0.9, c)
				S.show("tint", me, { c = c, dur = 0.9 })
				S.pose(model, "Jaw", CFrame.Angles(math.rad(-35), 0, 0), 0.4)
			end },
			-- carica con scia di vapore
			{ 1.3, function()
				if not (me.alive and lock and S.alive(rec)) then
					return
				end
				local from = me.pos
				local d = G.flatDir(from, lock)
				local goal = S.ground(lock - d * 2.5)
				local seen = {}
				local prev = from
				local puff = 0
				S.anim(0.4, function(a)
					if not me.alive then
						return
					end
					me.pos = S.ground(from:Lerp(goal, a))
					S.sweep(me, prev + UP * 2, me.pos + UP * 2, 2, 5 * k, { fx = item.fx, knock = 15, bag = rec }, seen)
					prev = me.pos
					if a - puff > 0.25 then
						puff = a
						S.show("smoke", me.pos, { c = STEAM, n = 3, dur = 0.8 })
					end
				end)
			end },
			-- SNAP!
			{ 1.75, function()
				if not (me.alive and lock and S.alive(rec)) then
					return
				end
				S.pose(model, "Jaw", CFrame.new(), 0.08)
				S.fx("bite", { model = model, pos = lock + UP * 2 })
				S.show("label", lock + UP * 4, { tx = "SNAP!", c = c })
				S.hit(me, lock, 4.5, 12 * k, { fx = item.fx, knock = 25, bag = rec })
			end },
			-- la vela si richiude
			{ 2.4, function()
				for i = 1, #blades do
					blades[i]:close(0.3)
					S.remove(blades[i].part, 0.5)
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = { every = 6, range = 30, pause = 1, fn = function(me, target, dist)
				return sailCharge(me, target, rec)
			end }
		end,
	}
end
