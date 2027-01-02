-- GOBLIN (stella C): la banda corre e scoppia come sempre, ma ogni goblin ha anche il suo colpo da
-- borseggiatore: ridacchia "IH IH IH!", sotto il nemico compare un cerchio con il simbolo dei soldi,
-- il goblin gli sfreccia accanto e gli sfila le monete ("ZAC!", monete che schizzano), poi torna
-- indietro saltellando con il sacchetto ("MIE!") e lancia una bombetta fatta in casa (una pentolina
-- con la miccia): dove cade (cerchio verde) scoppia in una nuvola di fumo verde che rallenta.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 210, 60)
	local GREEN = Color3.fromRGB(120, 230, 80)
	local POT = Color3.fromRGB(90, 80, 70)

	local function pickpocket(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, GREEN)
		S.hold(me, 2.6)
		local home = me.pos
		local tp = S.ground(G.pos(t))
		local dir = G.flatDir(home, tp)
		me.facing = dir
		S.say(model, "IH IH IH!", GREEN, 0.8)
		S.warn(tp, 3, 0.6, GOLD)
		S.show("glyphs", tp + UP * 2, { tx = "$", c = GOLD, n = 4, mode = "rise" })

		S.seq({
			-- 1) sfreccia accanto e sfila le monete
			{ 0.6, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				local side = Vector3.new(-dir.Z, 0, dir.X)
				local pass = S.ground(tp + side * 1.5 + dir * 3)
				local from = me.pos
				S.fx("dash", { model = model, c = GOLD })
				S.anim(0.25, function(a)
					if me.alive then
						me.pos = S.ground(from:Lerp(pass, a))
					end
				end, function()
					if not (me.alive and S.alive(rec)) then
						return
					end
					local n = S.hit(me, tp, 3, 4 * k, { knock = 10, bag = rec })
					S.fx("coins", { pos = tp + UP })
					if n > 0 then
						S.show("label", tp + UP * 4, { tx = "ZAC!", c = GOLD })
					end
				end)
			end },
			-- 2) torna indietro saltellando col sacchetto
			{ 0.95, function()
				if not me.alive then
					return
				end
				local from = me.pos
				local bag = S.prop("coin", "bag", { GOLD }, 1.2)
				S.remove(bag, 1.2)
				S.say(model, "MIE!", GOLD, 0.7)
				S.anim(0.5, function(a)
					if me.alive then
						me.pos = S.ground(from:Lerp(home, a))
						me.hover = math.abs(math.sin(a * math.pi * 3)) * 1.5
						if bag.Parent then
							S.place(bag, CFrame.new(me.pos + UP * ((me.height or 3) + 1 + me.hover)))
						end
					end
				end, function()
					me.hover = 0
				end)
			end },
			-- 3) la bombetta fatta in casa
			{ 1.5, function()
				if not (me.alive and S.alive(rec) and t.alive) then
					return
				end
				local land = S.ground(G.pos(t))
				S.warn(land, 5, 0.75, c)
				local pot = S.part({ size = Vector3.new(1.2, 1, 1.2), shape = "Cylinder", color = POT, mat = "Metal", life = 1.2 })
				local fuse = S.part({ size = Vector3.new(0.3, 0.3, 0.3), shape = "Ball", color = Color3.fromRGB(255, 200, 80), neon = true, life = 1.2 })
				local from = me.pos + UP * ((me.height or 3) + 0.5)
				S.anim(0.75, function(a)
					if pot.Parent then
						local p = from:Lerp(land + UP * 0.5, a) + UP * (8 * 4 * a * (1 - a))
						pot.CFrame = CFrame.new(p) * CFrame.Angles(a * 9, 0, math.pi / 2)
						fuse.CFrame = CFrame.new(p + UP * 0.8)
					end
				end, function()
					S.remove(pot)
					S.remove(fuse)
					if not me.alive then
						return
					end
					S.fx("cloud", { pos = land, r = 5, c = c, time = 1.5 })
					S.show("smoke", land, { c = c, n = 6 })
					S.hit(me, land, 5, 6 * k, { knock = 20, slow = 2, fx = item.fx, bag = rec })
				end)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 5,
				range = 22,
				pause = 2.4,
				fn = function(me, t)
					return pickpocket(me, t, rec)
				end,
			}
		end,
	}
end
