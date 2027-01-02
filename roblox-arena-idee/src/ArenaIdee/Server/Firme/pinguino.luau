-- PINGUINO (stella B): "PISTAAA!" Davanti al pinguino si stende una pista di ghiaccio che cresce
-- verso il nemico (e' l'avviso). Si butta di pancia e ci scivola sopra travolgendo tutti come
-- birilli; in fondo fa un tuffo a bomba "SPLASH!" e chi e' vicino resta congelato. La pista resta
-- per un po' e fa scivolare piano chi ci passa.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ICE = Color3.fromRGB(170, 230, 255)

	local function slide(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		-- un pinguino alla volta
		local now = G.now()
		if rec.slideNext and now < rec.slideNext then
			if me.special then
				me.special.next = rec.slideNext + math.random() * 0.3
			end
			return false
		end
		rec.slideNext = now + 0.7
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, ICE)
		local h = math.clamp(me.height or 2, 1, 8)
		S.hold(me, 2.9)
		local from = me.pos
		local dir = G.flatDir(from, G.pos(t))
		me.facing = dir
		local len = math.clamp((G.pos(t) - from).Magnitude + 6, 12, 24)
		local to = S.ground(from + dir * len)

		-- 1) la pista di ghiaccio cresce (avviso)
		S.say(model, "PISTAAA!", c, 0.8)
		local track = S.part({ size = Vector3.new(3, 0.15, 0.2), color = c, mat = "Ice", transp = 0.15, life = 6 })
		S.anim(0.5, function(a)
			if track.Parent then
				local l = math.max(0.2, len * a)
				track.Size = Vector3.new(3, 0.15, l)
				track.CFrame = S.face(from + dir * (l / 2) + UP * 0.08, dir)
			end
		end)
		S.warn(to, 5, 1.0, c)

		-- 2) di pancia sulla pista
		S.seq({
			{ 0.55, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.say(model, "WIIII!", Color3.new(1, 1, 1), 0.7)
				local prev = from
				local seen = {}
				S.anim(0.8, function(a)
					if not (me.alive and model.Parent) then
						return
					end
					local p = S.ground(from + dir * len * a)
					me.pos = p
					me.facing = dir
					S.place(model, S.face(p + UP * h * 0.3, dir) * CFrame.Angles(math.rad(-80), 0, 0))
					local hit = S.sweep(me, prev + UP, p + UP, 2.2, 6 * k, { knock = 50, fx = item.fx, bag = rec }, seen)
					for i = 1, #hit do
						S.show("label", G.pos(hit[i]) + UP * 3, { tx = "SCIVOLATA DI PANCIA!", c = c })
						local near = G.targets(me.team, G.pos(hit[i]), 5)
						for j = 1, #near do
							S.status(near[j].u, "slow", 1.5, 0.5, me)
						end
					end
					if math.random() < 0.3 then
						S.fx("poof", { pos = p, r = 1, c = c })
					end
					prev = p
				end)
			end },
			-- 3) tuffo a bomba in fondo: congela chi e' vicino
			{ 1.4, function()
				if not me.alive then
					return
				end
				local p0 = me.pos
				S.anim(0.25, function(a)
					if me.alive and model.Parent then
						me.hover = 3 * math.sin(a * math.pi)
						S.place(model, S.face(p0 + UP * me.hover, dir) * CFrame.Angles(math.rad(-80 + 170 * a), 0, 0))
					end
				end, function()
					if not (me.alive and S.alive(rec)) then
						return
					end
					me.hover = 0
					S.fx("spikes", { pos = to, r = 5, c = c })
					S.fx("nova", { pos = to, r = 5, c = c })
					S.hit(me, to, 5, 4 * k, { knock = 10, freeze = 1.2, fx = item.fx, bag = rec })
					S.show("label", to + UP * 3, { tx = "SPLASH!", c = c })
				end)
			end },
		})

		-- 4) la pista resta e fa scivolare
		S.loop(function(dt, tt)
			if tt > 5 or not S.alive(rec) or not track.Parent then
				if track.Parent then
					S.fade(track, 0.6)
				end
				return false
			end
			if tt > 0.6 and math.floor(tt * 4) ~= math.floor((tt - dt) * 4) then
				local list = G.targets(me.team, (from + to) / 2, len / 2 + 2)
				for i = 1, #list do
					local o = list[i].u
					if G.hitDist(o, from, to) <= 1.5 + (o.radius or 1) then
						S.status(o, "slow", 0.4, 0.5, me)
					end
				end
			end
			return true
		end, 6)
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 8,
				range = 24,
				pause = 2.8,
				fn = function(me, t)
					return slide(me, t, rec)
				end,
			}
		end,
	}
end
