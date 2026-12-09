-- UNICORNO DI PELUCHE (stella M, summon): l'unicornino di pezza ti rimette in sesto come sempre. Ogni tanto
-- grida "LANCIO DEGLI ANELLI!" come al luna park, ma il paletto e' il nemico: col corno lancia tre cerchi
-- colorati che girano in aria e gli cadono attorno uno sopra l'altro, "CENTRO!" (il cerchio a terra avvisa),
-- rallentandolo; e a ogni centro tu vinci un po' di vita. Al terzo: "TRIS! PREMIO!", gli anelli si
-- stringono e saltano via insieme, lanciandolo in aria tra i coriandoli.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local HOOPS = { Color3.fromRGB(255, 120, 190), Color3.fromRGB(120, 210, 255), Color3.fromRGB(250, 210, 60) }
	local SEG = 5

	local function toss(me, t, rec)
		local u = S.owner(rec)
		if not (S.alive(rec) and u and u.alive and me.alive and me.model) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[2] or HOOPS[1])
		local P = S.ground(G.pos(t))
		local L = 2.9
		S.hold(me, 2.4)
		S.say(me.model, "LANCIO DEGLI ANELLI!", item.colors[1] or HOOPS[1], 0.8)
		local rings = {}
		S.loop(function(dt)
			for i = 1, #rings do
				local r = rings[i]
				r.spin = r.spin + r.spd * (dt or 0.03)
				for j = 1, SEG do
					local s = r.segs[j]
					if s.Parent then
						local a = r.spin + j * 2 * math.pi / SEG
						local mid = r.pos + Vector3.new(math.cos(a), 0, math.sin(a)) * r.R * 0.81
						s.Size = Vector3.new(0.35, 0.35, 2 * r.R * 0.59)
						s.CFrame = CFrame.lookAt(mid, mid + Vector3.new(-math.sin(a), 0, math.cos(a)))
					end
				end
			end
			return #rings == 0 or rings[1].segs[1].Parent ~= nil
		end, L)
		local function throw(i)
			if not (S.alive(rec) and me.alive) then
				return
			end
			local r = { pos = me.pos + UP * ((me.height or 2) + 0.5), R = 2.6, spin = 0, spd = 9, segs = {} }
			for j = 1, SEG do
				r.segs[j] = S.part({ size = Vector3.new(0.35, 0.35, 1), color = HOOPS[i], neon = true, life = L })
			end
			rings[#rings + 1] = r
			S.warn(P, 3, 0.75, c)
			local from = r.pos
			local high = P + UP * 5
			local y = 0.3 + (i - 1) * 0.45
			S.anim(0.5, function(a)
				r.pos = from:Lerp(high, a) + UP * 3 * math.sin(a * math.pi)
			end, function()
				S.anim(0.2, function(a)
					r.pos = high:Lerp(P + UP * y, a * a)
				end, function()
					r.spd = 2
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", P + UP * 4.5, { tx = "CENTRO!", c = HOOPS[i], size = 0.8 })
					S.hit(me, P, 3, 2 * k, { knock = 0, slow = 1.5, fx = item.fx, bag = rec })
					G.heal(u, 3 * k)
				end)
			end)
		end
		S.seq({
			{ 0.1, function() throw(1) end },
			{ 0.6, function() throw(2) end },
			{ 1.1, function() throw(3) end },
			{ 1.85, function()
				S.say(P + UP * 5, "TRIS! PREMIO!", HOOPS[3], 0.8)
				S.warn(P, 3.4, 0.6, c)
				for i = 1, #rings do
					local r = rings[i]
					r.spd = 14
					S.anim(0.5, function(a)
						r.R = 2.6 - 1.4 * a
					end)
				end
			end },
			{ 2.45, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.show("confetti", P + UP * 3, { c = HOOPS[1], c2 = HOOPS[2], n = 14 })
				S.hit(me, P, 3.4, 5 * k, { knock = 8, up = 16, fx = item.fx, bag = rec })
				G.heal(u, 4 * k)
				for i = 1, #rings do
					local r = rings[i]
					local from = r.pos
					S.anim(0.4, function(a)
						r.pos = from + UP * (8 + i * 2) * a
						r.R = 1.2 + 3 * a
					end)
					for j = 1, SEG do
						S.fade(r.segs[j], 0.4)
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
				range = 36,
				pause = 2.4,
				next = G.now() + 0.4,
				fn = function(me, t)
					return toss(me, t, rec)
				end,
			}
		end,
	}
end
