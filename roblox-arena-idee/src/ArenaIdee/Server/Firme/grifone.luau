-- GRIFONE (stella D): vola e ghermisce come sempre, ma la sua mossa e' il RATTO: sale strillando
-- "KRAAA!", un cerchio segna il nemico (avviso) e scende in picchiata con gli artigli aperti: lo afferra
-- e lo porta su in alto. Poi apre gli artigli: sotto si allarga un secondo cerchio e il nemico ricade
-- sul gruppo "TUMP!". Una sua piuma dorata scende fino a te e ti fa planare leggero.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 200, 70)
	local WIND = Color3.fromRGB(240, 245, 255)

	local function claws(model, open)
		local a = open and math.rad(-60) or math.rad(25)
		S.pose(model, "LegL", CFrame.Angles(a, 0, 0), 0.15)
		S.pose(model, "LegR", CFrame.Angles(a, 0, 0), 0.15)
	end

	local function snatch(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, GOLD)
		local owner = S.owner(rec)
		S.hold(me, 3.4)
		local h0 = me.hover or 8
		S.say(model, "KRAAA!", c, 0.8)
		S.pose(model, "WingL", CFrame.Angles(0, 0, math.rad(45)), 0.2)
		S.pose(model, "WingR", CFrame.Angles(0, 0, math.rad(-45)), 0.2)
		claws(model, true)
		local spot = S.ground(G.pos(t))
		S.warn(spot, 3.5, 0.7, c)
		local carried = nil
		S.seq({
			{ 0.7, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				local p0, hs = me.pos, me.hover or h0
				S.anim(0.25, function(a)
					if me.alive then
						me.pos = S.ground(p0:Lerp(spot, a))
						me.hover = hs + (2 - hs) * a
						me.facing = G.flatDir(p0, spot)
					end
				end, function()
					if not (me.alive and S.alive(rec)) then
						return
					end
					claws(model, false)
					S.show("label", spot + UP * 4, { tx = "PRESO!", c = c })
					local n, list = S.hit(me, spot, 3.5, 6 * k, { knock = 0, fx = item.fx, bag = rec })
					if list[1] then
						carried = list[1].u
						G.knock(carried, UP * 70)
					end
					S.anim(0.6, function(a)
						if me.alive then
							me.hover = 2 + 14 * S.ease.out(a)
						end
					end)
				end)
			end },
			-- lascia cadere: secondo avviso dove ricadra'
			{ 1.7, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				claws(model, true)
				local drop = carried and carried.alive and S.ground(G.pos(carried)) or spot
				S.say(model, "SOTTO!", c, 0.6)
				S.warn(drop, 5, 0.7, c)
				G.after(0.7, function()
					if not (me.alive and S.alive(rec)) then
						return
					end
					S.fx("quake", { pos = drop, r = 8 })
					S.show("label", drop + UP * 4, { tx = "TUMP!", c = c })
					S.hit(me, drop, 5, 8 * k, { knock = 40, stun = 0.5, fx = item.fx, bag = rec })
				end, "grifone")
				S.pose(model, "WingL", CFrame.new(), 0.3)
				S.pose(model, "WingR", CFrame.new(), 0.3)
			end },
			-- la piuma dorata che fa planare chi l'ha creato
			{ 2.4, function()
				claws(model, false)
				if not (owner and owner.alive and owner.root) then
					return
				end
				local f = S.part({ size = Vector3.new(0.2, 0.6, 2), shape = "Wedge", color = c, neon = true, life = 2 })
				local top = G.pos(owner) + UP * 9
				S.anim(1, function(a)
					if f.Parent and owner.alive then
						local p = top:Lerp(G.pos(owner) + UP * 2, a) + Vector3.new(math.sin(a * 9) * 1.2, 0, 0)
						f.CFrame = CFrame.new(p) * CFrame.Angles(0, a * 6, math.sin(a * 9) * 0.5)
					end
				end, function()
					S.remove(f)
					if owner.alive then
						S.show("sparkle", owner, { c = WIND, n = 8 })
						G.motion(owner, "glide", 3)
					end
				end)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 30,
				pause = 3.2,
				next = G.now() + 1.2,
				fn = function(me, t)
					return snatch(me, t, rec)
				end,
			}
		end,
	}
end
