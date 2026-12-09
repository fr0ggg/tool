-- MICROEROE (stella K, summon): i cinque eroi grandi come un pollice pizzicano le caviglie come sempre.
-- Ogni tanto il capo grida "TUTTI INSIEME!": tutti corrono sotto il nemico e si mettono in cerchio (il
-- cerchio a terra avvisa), alzano le braccine e "ISSA!": lo sollevano di peso come una squadra di formiche.
-- Lo portano su, "UNO!... DUE!...", e al "VIAAA!" lo lanciano lontano: piccoli piccoli, ma insieme fortissimi.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 215, 70)

	local function team(me, t, rec)
		if rec.mBusy or not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or Color3.fromRGB(220, 40, 40))
		rec.mBusy = true
		local P = S.ground(G.pos(t))
		local d = G.flatDir(me.pos, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local crew = {}
		for _, h in ipairs(rec.units or {}) do
			if h.alive and h.model and h.model.Parent then
				crew[#crew + 1] = h
			end
		end
		S.say(me.model, "TUTTI INSIEME!", GOLD, 0.8)
		S.warn(P, 3.5, 0.95, c)
		for i = 1, #crew do
			local h = crew[i]
			S.hold(h, 2.6)
			local a = (i - 1) * math.pi * 2 / #crew
			local from = h.pos
			local to = P + Vector3.new(math.cos(a), 0, math.sin(a)) * 1.6
			to = Vector3.new(to.X, from.Y, to.Z)
			S.anim(0.55, function(x)
				if h.alive then
					h.pos = from:Lerp(to, x)
					h.facing = G.flatDir(h.pos, P)
				end
			end)
		end
		local function arms(up)
			for i = 1, #crew do
				local h = crew[i]
				if h.alive and h.model then
					S.pose(h.model, "ArmL", up and CFrame.Angles(math.pi, 0, 0) or CFrame.new(), 0.15)
					S.pose(h.model, "ArmR", up and CFrame.Angles(math.pi, 0, 0) or CFrame.new(), 0.15)
					h.hover = up and 2.5 or 0
				end
			end
		end
		S.seq({
			{ 0.95, function()
				if not S.alive(rec) then
					return
				end
				arms(true)
				S.show("label", P + UP * 5, { tx = "ISSA!", c = GOLD, size = 1.1 })
				local _, list = S.hit(me, P, 3.5, 4 * k, { knock = 0, up = 30, stun = 0.6, fx = item.fx, bag = rec })
				for i = 1, #list do
					S.status(list[i].u, "lift", 0.9, 1, me)
				end
				S.warn(P, 3.5, 0.9, c)
			end },
			{ 1.3, function()
				if S.alive(rec) then
					S.show("label", P + UP * 7, { tx = "UNO!", c = c, size = 0.8 })
				end
			end },
			{ 1.6, function()
				if S.alive(rec) then
					S.show("label", P + UP * 7.5, { tx = "DUE!", c = c, size = 0.9 })
				end
			end },
			{ 1.85, function()
				if not S.alive(rec) then
					return
				end
				S.show("label", P + UP * 8, { tx = "VIAAA!", c = GOLD, size = 1.3 })
				S.show("confetti", P + UP * 3, { c = c, c2 = GOLD, n = 12 })
				S.hit(me, P - d * 2, 4, 7 * k, { knock = 50, up = 12, fx = item.fx, bag = rec })
				arms(false)
			end },
			{ 2.6, function()
				rec.mBusy = nil
				for i = 1, #crew do
					S.release(crew[i])
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			rec.mN = (rec.mN or 0) + 1
			if rec.mN ~= 1 then
				return
			end
			u.special = {
				every = 8,
				range = 30,
				pause = 2.6,
				next = G.now() + 0.6,
				fn = function(me, t)
					return team(me, t, rec)
				end,
			}
		end,
	}
end
