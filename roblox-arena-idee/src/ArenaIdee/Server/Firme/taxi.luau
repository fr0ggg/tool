-- TAXI (stella D, cavalcatura): il taxi arriva suonando "BEEP BEEP! TAXI!" e ti carica al volo sul tetto per un
-- breve passaggio. Poi corre normale. Ogni tanto si ferma e accende la scritta sul tetto: il tassametro scatta
-- ("1,50"... "6,00") e a ogni scatto spara una monetina sul cerchio del nemico. "FINE CORSA!": si segna la
-- corsia, il taxi sfreccia accanto al nemico e spalanca la portiera di colpo: "SBAM!", chi passa la prende in faccia.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YELLOW = Color3.fromRGB(255, 210, 40)
	local COIN = Color3.fromRGB(255, 200, 60)
	local FARES = { "1,50", "3,00", "4,50", "6,00" }

	local function dims(model, h)
		local ok, _, size = pcall(function()
			return model:GetBoundingBox()
		end)
		if ok and typeof(size) == "Vector3" then
			return math.clamp(math.max(size.X, size.Z), h, h * 4), math.clamp(math.min(size.X, size.Z), h * 0.5, h * 2)
		end
		return h * 2.2, h
	end

	local function ride(me, t, rec)
		local model = me.model
		if me.busy or not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or YELLOW)
		local h = math.clamp(S.height(model), 2, 8)
		local L, W = dims(model, h)
		me.busy = true
		me.dash = nil
		S.hold(me, 4)
		S.say(model, "BEEP BEEP!", c, 0.8)
		local sign = S.part({ size = Vector3.new(W * 0.4, h * 0.18, h * 0.3), color = c, neon = true, life = 4,
			cf = S.cf(model) * CFrame.new(0, h + h * 0.1, 0) })
		-- il tassametro: quattro scatti, quattro monetine
		for i = 1, 4 do
			S.seq({ { 0.3 + (i - 1) * 0.35, function()
				if not (sign.Parent and me.alive and t.alive and S.alive(rec)) then
					return
				end
				S.show("label", sign.Position + UP * 1.5, { tx = FARES[i], c = COIN, size = 0.8 })
				local land = S.ground(G.pos(t))
				S.warn(land, 2.5, 0.55, COIN)
				local coin = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 0.9, 0.9), color = COIN, mat = "Metal", life = 1 })
				S.fly(coin, sign.Position, land + UP * 0.5, 0.55, 5, function()
					S.remove(coin)
					S.fx("coins", { pos = land + UP })
					if me.alive then
						S.hit(me, land, 2.5, 3 * k, { knock = 10, fx = item.fx, bag = rec })
					end
				end, 3)
			end } })
		end
		-- portiera destra (cardine sul bordo davanti)
		local dw = L * 0.28
		local door = S.lid(model, { size = Vector3.new(0.2, h * 0.45, dw), pos = Vector3.new(W * 0.5 + 0.1, h * 0.4, -L * 0.05),
			hinge = Vector3.new(0, 0, -dw / 2), axis = "y", color = c })
		S.seq({
			{ 1.8, function()
				if not (me.alive and t.alive and S.alive(rec)) then
					return
				end
				S.say(model, "FINE CORSA!", c, 0.9)
				local A = me.pos
				local tp = S.ground(G.pos(t))
				local d0 = G.flatDir(A, tp)
				local pass = tp - Vector3.new(-d0.Z, 0, d0.X) * 3.2
				local dir = G.flatDir(A, pass)
				local B = S.ground(A + dir * ((Vector3.new(pass.X, A.Y, pass.Z) - A).Magnitude + 10))
				S.fx("line", { from = A + UP * 0.2, to = B + UP * 0.2, c = c, w = W })
				S.warn(tp, 3.2, 0.8, c)
				S.seq({ { 0.8, function()
					if not (me.alive and S.alive(rec)) then
						return
					end
					door:open(0.12, 95)
					local seen = {}
					local last = door.part.Position
					S.anim(0.5, function(a)
						if not me.alive then
							return
						end
						me.pos = S.ground(A:Lerp(B, a))
						me.facing = dir
						local dp = door.part.Position
						local hits = S.sweep(me, last, dp, 2, 8 * k, { knock = 60, fx = item.fx, bag = rec }, seen)
						last = dp
						for j = 1, #hits do
							S.show("label", G.pos(hits[j]) + UP * 4, { tx = "SBAM!", c = Color3.new(1, 1, 1) })
							S.shake(G.pos(hits[j]), 0.6)
						end
					end, function()
						door:close(0.2)
					end)
				end } })
			end },
			{ 3.9, function()
				me.busy = nil
				S.release(me)
				S.remove(door.part)
				S.remove(sign)
			end },
		})
		return true
	end

	return {
		onSpawn = function(rec)
			local taxi = rec.units[1]
			local u = S.owner(rec)
			if not (taxi and taxi.model and u) then
				return
			end
			S.say(taxi.model, "BEEP BEEP! TAXI!", YELLOW, 1.2)
			S.seq({ { 0.4, function()
				if S.alive(rec) and taxi.alive and u.alive then
					S.ride(u, taxi.model, 2)
					S.say(u.model, "SALI!", YELLOW, 0.8)
				end
			end } })
		end,
		onUnit = function(u, rec)
			u.special = { every = 7, range = 30, pause = 1, fn = function(me, target)
				return ride(me, target, rec)
			end }
		end,
	}
end
