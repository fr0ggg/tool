-- ORCO (stella D): gli orchi normali restano. Quando uno arriva vicino a un nemico annusa l'aria
-- ("SNIFF SNIFF... ODORE DI MERENDA!") e alza le braccia: sotto il nemico si accende il cerchio.
-- Se lo prende, lo fa roteare attorno a se' come una mazza (anello d'avviso: chi c'e' dentro viene
-- spazzato) e poi lo lancia lontano con un rutto soddisfatto: "BUUURP!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(110, 170, 70)
	local BURP = Color3.fromRGB(170, 210, 90)

	local function swing(me, t, rec)
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, GREEN)
		S.hold(me, 3.4)
		S.say(me.model, "SNIFF SNIFF... ODORE DI MERENDA!", c, 1.2)
		S.pose(me.model, "ArmL", CFrame.Angles(-2.4, 0, 0), 0.3)
		S.pose(me.model, "ArmR", CFrame.Angles(-2.4, 0, 0), 0.3)
		local P = S.ground(G.pos(t))
		S.warn(P, 3, 0.7, c)
		G.after(0.7, function()
			if not (S.alive(rec) and me.alive and t.alive) then
				return
			end
			local tp = G.pos(t)
			if Vector3.new(tp.X - P.X, 0, tp.Z - P.Z).Magnitude > 3.5 then
				S.say(me.model, "UFFA!", c, 0.7)
				S.pose(me.model, "ArmL", CFrame.new(), 0.3)
				S.pose(me.model, "ArmR", CFrame.new(), 0.3)
				return
			end
			S.say(t.model, "EHI! GIU' LE MANI!", Color3.new(1, 1, 1), 0.9)
			-- la "maniglia" invisibile su cui gira il malcapitato
			local center = me.pos
			local R = 5
			local handle = S.part({ size = Vector3.new(2, 0.4, 2), transp = 1, cf = CFrame.new(tp), life = 2.4 })
			S.ride(t, handle, 1.6)
			S.warn(S.ground(center), R + 1.5, 0.6, Color3.fromRGB(255, 70, 50))
			local seen = { [t] = true }
			local prev = nil
			local a0 = math.atan2(tp.Z - center.Z, tp.X - center.X)
			S.anim(1.6, function(a)
				if not (me.alive and t.alive and handle.Parent) then
					return
				end
				local ang = a0 + a * a * math.pi * 6
				local p = center + Vector3.new(math.cos(ang), 0, math.sin(ang)) * R + UP * (1 + a * 2)
				handle.CFrame = CFrame.new(p)
				if not t.player then
					t.pos = S.ground(p)
				end
				me.facing = G.flatDir(center, p)
				-- dopo l'avviso spazza chi c'e' nell'anello
				if a > 0.38 and prev then
					local got = S.sweep(me, prev, p, 2, 7 * k, { knock = 50, fx = item.fx, bag = rec }, seen)
					if got[1] then
						S.show("label", p + UP * 3, { tx = "TONK!", c = c })
					end
				end
				prev = p
			end, function()
				S.unride(t)
				S.remove(handle)
				if not (S.alive(rec) and me.alive and t.alive) then
					return
				end
				S.pose(me.model, "ArmL", CFrame.new(), 0.3)
				S.pose(me.model, "ArmR", CFrame.new(), 0.3)
				local d = G.flatDir(center, G.pos(t))
				S.hitOne(me, t, 6 * k, { knock = 0, bag = rec })
				G.knock(t, d * 90 + UP * 55)
				S.say(me.model, "BUUURP!", BURP, 1)
				S.show("smoke", me, { c = BURP, n = 8 })
			end)
		end, "orco presa")
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 9,
				range = 9,
				pause = 3,
				fn = function(me, t)
					if not (S.alive(rec) and t and t.alive) or (rec.grabUntil and G.now() < rec.grabUntil) then
						return false
					end
					rec.grabUntil = G.now() + 6
					swing(me, t, rec)
					return true
				end,
			}
		end,
	}
end
