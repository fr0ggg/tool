-- GORILLA (stella B): atterra con un balzo che crepa il terreno e suona il petto come un tamburo:
-- "BOM! BOM! BOM!" con anelli d'urto che si vedono, mentre sale la barra della RABBIA.
-- La sua combo in battaglia:
--  1. TAMBURO: tre colpi sul petto, il cerchio si accende al primo e al terzo l'onda spinge via tutti;
--  2. SACCO DI PATATE: balzo ad arco sul nemico (cerchio dove atterra); se lo prende lo solleva sopra la
--     testa ("PRESO!") e lo lancia lontano ("VIAAA!");
--  3. DOPPIO PUGNO: alza le braccia unite, cerchio rosso, e le abbatte a terra: crepe a raggiera e
--     tutti storditi.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DRUM = Color3.fromRGB(255, 170, 60)
	local RAGE = Color3.fromRGB(230, 50, 40)
	local DIRT = Color3.fromRGB(90, 70, 50)

	local function beat(model, i)
		local arm = (i % 2 == 1) and "ArmL" or "ArmR"
		S.pose(model, arm, CFrame.Angles(math.rad(80), 0, math.rad(i % 2 == 1 and 40 or -40)), 0.08)
		G.after(0.14, function()
			if model.Parent then
				S.pose(model, arm, CFrame.new(), 0.1)
			end
		end, "tamburo")
	end

	-- crepe a raggiera sul terreno
	local function cracks(at, r, n)
		for i = 1, n do
			local a = i * math.pi * 2 / n + math.random() * 0.4
			local d = Vector3.new(math.cos(a), 0, math.sin(a))
			local len = r * (0.6 + math.random() * 0.4)
			local p = at + d * (len / 2) + UP * 0.08
			local cr = S.part({ size = Vector3.new(0.35, 0.1, len), cf = CFrame.lookAt(p, p + d), color = DIRT, mat = "Slate", life = 2.5 })
			S.seq({ { 1.6, function()
				if cr.Parent then
					S.fade(cr, 0.8)
				end
			end } })
		end
	end

	local function combo(me, t, rec)
		local model = me.model
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, DRUM)
		S.hold(me, 4.6)
		-- 1) tamburo
		local home = me.pos
		S.warn(home, 7, 0.75, c)
		S.show("meter", model, { tx = "RABBIA", c = RAGE, dur = 0.8 })
		for i = 1, 3 do
			S.seq({
				{ (i - 1) * 0.35, function()
					if not (me.alive and model.Parent) then
						return
					end
					beat(model, i)
					S.say(model, "BOM!", c, 0.3)
					S.show("ring", me.pos + UP * 2, { c = c, r = 3 + i * 1.5, n = 1 })
				end },
			})
		end
		S.seq({
			{ 0.75, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.fx("pulse", { c = c, pos = home + UP, r = 7 })
				S.hit(me, home, 7, 4 * k, { knock = 45, fx = item.fx, bag = rec })
			end },
			-- 2) balzo sul nemico
			{ 1.0, function()
				if not (me.alive and S.alive(rec) and t.alive) then
					return
				end
				local p0 = me.pos
				local d = G.flatDir(p0, G.pos(t))
				local land = S.ground(G.pos(t) - d * 1.5)
				me.facing = d
				S.warn(land, 4, 0.65, RAGE)
				S.say(model, "UUUH-HA!", RAGE, 0.6)
				S.pose(model, "ArmL", CFrame.Angles(math.rad(170), 0, 0), 0.2)
				S.pose(model, "ArmR", CFrame.Angles(math.rad(170), 0, 0), 0.2)
				local h0 = me.hover or 0
				S.anim(0.65, function(a)
					if me.alive then
						me.pos = S.ground(p0:Lerp(land, a))
						me.hover = h0 + 9 * 4 * a * (1 - a)
					end
				end, function()
					if not (me.alive and S.alive(rec)) then
						return
					end
					me.hover = h0
					S.fx("thud", { pos = land, r = 4 })
					local grabbed = nil
					if t.alive and (S.ground(G.pos(t)) - land).Magnitude <= 4 + (t.radius or 1) then
						grabbed = t
					end
					if not grabbed then
						S.hit(me, land, 4, 5 * k, { knock = 30, bag = rec })
						return
					end
					-- lo solleva sopra la testa e lo lancia
					S.status(grabbed, "grab", 0.9, 1, me)
					S.say(model, "PRESO!", RAGE, 0.7)
					S.hitOne(me, grabbed, 3 * k, { knock = 0, bag = rec })
					S.seq({
						{ 0.75, function()
							if not (me.alive and grabbed.alive and S.alive(rec)) then
								return
							end
							S.pose(model, "ArmL", CFrame.Angles(math.rad(60), 0, 0), 0.1)
							S.pose(model, "ArmR", CFrame.Angles(math.rad(60), 0, 0), 0.1)
							S.say(model, "VIAAA!", RAGE, 0.7)
							G.clearStatus(grabbed, "grab")
							S.hitOne(me, grabbed, 7 * k, { knock = 0, fx = item.fx, bag = rec })
							G.knock(grabbed, me.facing * 70 + UP * 45)
							S.fx("dash", { model = grabbed.model, c = c })
						end },
					})
				end)
			end },
			-- 3) doppio pugno a terra
			{ 2.8, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.pose(model, "ArmL", CFrame.Angles(math.rad(175), 0, math.rad(-15)), 0.25)
				S.pose(model, "ArmR", CFrame.Angles(math.rad(175), 0, math.rad(15)), 0.25)
				S.say(model, "GRRRAAAH!", RAGE, 0.7)
				local at = S.ground(me.pos + me.facing * 2.5)
				S.warn(at, 8, 0.7, RAGE)
				S.seq({
					{ 0.7, function()
						if not (me.alive and S.alive(rec)) then
							return
						end
						S.pose(model, "ArmL", CFrame.Angles(math.rad(-30), 0, 0), 0.08)
						S.pose(model, "ArmR", CFrame.Angles(math.rad(-30), 0, 0), 0.08)
						cracks(at, 8, 6)
						S.fx("quake", { pos = at, r = 9, big = true })
						S.show("label", at + UP * 5, { tx = "SBAAM!", c = RAGE })
						S.hit(me, at, 8, 9 * k, { knock = 40, up = 30, stun = 0.6, fx = item.fx, bag = rec })
					end },
					{ 1.2, function()
						if model.Parent then
							S.pose(model, "ArmL", CFrame.new(), 0.3)
							S.pose(model, "ArmR", CFrame.new(), 0.3)
						end
					end },
				})
			end },
		})
		return true
	end

	return {
		onSpawn = function(rec)
			for _, me in ipairs(rec.units) do
				if me.alive and me.model then
					S.hold(me, 2)
					local h0 = me.hover or 0
					S.anim(0.5, function(a)
						if me.alive then
							me.hover = h0 + 18 * (1 - a * a)
						end
					end, function()
						if not me.alive then
							return
						end
						me.hover = h0
						cracks(me.pos, 6, 5)
						S.fx("thud", { pos = me.pos, r = 6 })
						S.shake(me.pos, 1)
						for i = 1, 4 do
							G.after(0.25 + i * 0.25, function()
								if me.alive and me.model then
									beat(me.model, i)
									S.say(me.model, (i == 4) and "BOM-BOM!" or "BOM!", DRUM, 0.3)
									S.show("ring", me.pos + UP * 2, { c = DRUM, r = 4 + i, n = 1 })
								end
							end, "tamburo")
						end
						S.show("meter", me.model, { tx = "RABBIA", c = RAGE, dur = 1.2 })
					end)
				end
			end
		end,
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 26,
				pause = 4.2,
				next = G.now() + 2.2,
				fn = function(me, t)
					if not (me.model and me.model.Parent and t and t.alive) then
						return false
					end
					return combo(me, t, rec)
				end,
			}
		end,
	}
end
