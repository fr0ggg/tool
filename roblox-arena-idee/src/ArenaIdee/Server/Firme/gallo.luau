-- GALLO (stella E, aura): il gallo fa la guardia come sempre, ma ogni tanto ti svolazza IN TESTA.
-- Lassu' gonfia il petto per un secondo (diventa sempre piu' tondo, cresta all'insu', anello rosso d'avviso
-- attorno a te) e poi lancia un CHICCHIRICHI' assordante: ti toglie di dosso gli effetti negativi
-- (fuoco, gelo, lentezza...) e i nemici vicini saltano in aria dallo spavento. Poi torna giu' tutto fiero.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(230, 50, 40)
	local GOLD = Color3.fromRGB(255, 200, 60)
	local BAD = { "burn", "poison", "freeze", "stun", "slow", "sticky", "confuse", "charm", "blind", "shrink", "glue", "sleep" }

	local function crow(me, rec)
		local model = me.model
		local o = S.owner(rec)
		if not (model and model.Parent and o and o.alive and o.root and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or RED)
		local okS, sc0 = pcall(function()
			return model:GetScale()
		end)
		local sc = (okS and type(sc0) == "number") and math.max(0.3, sc0) or 1
		S.hold(me, 3.2)
		S.say(model, "CO-CO?", GOLD, 0.6)
		-- svolazza sulla tua testa e ci resta sopra
		local from = me.pos
		S.anim(0.45, function(a)
			if me.alive and o.alive then
				me.pos = S.ground(from:Lerp(G.pos(o), a))
				me.hover = 5.2 * a + 4 * a * (1 - a)
			end
		end)
		S.pose(model, "WingL", CFrame.Angles(0, 0, math.rad(-60)), 0.1)
		S.pose(model, "WingR", CFrame.Angles(0, 0, math.rad(60)), 0.1)
		local riding = true
		S.loop(function(dt, t)
			if not (riding and me.alive and o.alive) then
				return false
			end
			if t > 0.45 then
				me.pos = S.ground(G.pos(o))
				me.hover = 5.2
				me.facing = S.dir(o, rec.ps.aim)
			end
			return true
		end, 3)
		S.seq({
			{ 0.5, function()
				if not (me.alive and o.alive) then
					return
				end
				-- gonfia il petto: anello d'avviso attorno a te
				S.pose(model, "WingL", CFrame.new(), 0.15)
				S.pose(model, "WingR", CFrame.new(), 0.15)
				S.pose(model, "Head", CFrame.Angles(math.rad(35), 0, 0), 0.8)
				S.grow(model, sc, sc * 1.45, 0.9)
				S.warn(S.ground(G.pos(o)), 15, 1, c)
				S.say(model, "HHHMMM...", GOLD, 0.9)
			end },
			{ 1.5, function()
				if not (me.alive and o.alive and S.alive(rec)) then
					return
				end
				S.pose(model, "Head", CFrame.Angles(math.rad(-25), 0, 0), 0.08)
				S.pose(model, "Jaw", CFrame.Angles(math.rad(30), 0, 0), 0.08)
				local at = S.ground(G.pos(o))
				S.show("label", at + UP * 9, { tx = "CHICCHIRICHI'!", c = GOLD })
				S.show("ring", at + UP * 6, { c = c, r = 15, n = 3 })
				S.show("shake", at, { r = 20, size = 0.6 })
				local cleaned = 0
				for i = 1, #BAD do
					if o.status and o.status[BAD[i]] then
						G.clearStatus(o, BAD[i])
						cleaned = cleaned + 1
					end
				end
				if cleaned > 0 then
					S.show("sparkle", o, { c = GOLD, n = 10 })
				end
				S.hit(o, at, 15, 6 * k, { knock = 30, up = 45, fx = item.fx, bag = rec })
				local list = S.targets(o.team, at, 15)
				for i = 1, #list do
					S.say(G.pos(list[i].u) + UP * 3, "AAAH!", Color3.new(1, 1, 1), 0.6)
				end
			end },
			{ 2.1, function()
				if model.Parent then
					S.pose(model, "Jaw", CFrame.new(), 0.15)
					S.pose(model, "Head", CFrame.new(), 0.2)
					S.grow(model, sc * 1.45, sc, 0.4)
				end
			end },
			{ 2.5, function()
				riding = false
				if not (me.alive and model.Parent) then
					return
				end
				local top = me.pos
				local land = S.ground(top + Vector3.new(2.5, 0, 2.5))
				S.anim(0.4, function(a)
					if me.alive then
						me.pos = S.ground(top:Lerp(land, a))
						me.hover = 5.2 * (1 - a)
					end
				end)
				S.say(model, "CO-CO!", GOLD, 0.6)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 34,
				pause = 3.2,
				next = G.now() + 0.4,
				fn = function(me)
					return crow(me, rec)
				end,
			}
		end,
	}
end
