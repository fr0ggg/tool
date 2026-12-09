-- LAMANTINO (stella H, buff): diventi pacifico e cicciottello come sempre. In piu' accanto a te galleggia
-- un lamantino gigante: i proiettili che ti arrivano vicino gli rimbalzano sulla pancia ("BOING!"). Sotto
-- il nemico si apre una pozza azzurra al rallentatore ("pian... pianino..."): il lamantino ci nuota dentro
-- con tutta calma... e poi gli molla una PANCIATA che lo spedisce lontanissimo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SEA = Color3.fromRGB(110, 190, 230)
	local SKIN = Color3.fromRGB(150, 150, 160)

	local function run(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, SEA)
		local sz = math.clamp(item.size or 1, 0.8, 1.5)
		local dir = S.dir(u, ps.aim)
		local right = Vector3.new(-dir.Z, 0, dir.X)
		local cow = S.model(item, { height = 3.5 * sz })
		S.remove(cow, 3.6)
		local st = { pos = G.pos(u) + right * 4 + UP * 2, roll = 0, face = dir, follow = true }
		local bounced = {}
		S.say(cow, "MUUUH...", c, 0.8)
		S.loop(function(dt, t)
			if not (cow.Parent and u.alive) or t > 3.4 then
				return false
			end
			if st.follow then
				st.pos = G.pos(u) + right * 4 + UP * 2
			end
			if t < 2.6 then
				-- i proiettili vicini rimbalzano sulla pancia
				local list = S.projectiles(u, G.pos(u), 9)
				for i = 1, #list do
					local p = list[i]
					if not bounced[p] and p.vel then
						bounced[p] = true
						p.vel = -p.vel
						S.show("label", p.pos or st.pos, { tx = "BOING!", c = c, size = 0.7 })
					end
				end
			end
			local bob = math.sin(t * 2.5) * 0.4
			S.place(cow, S.face(st.pos + UP * bob, st.face) * CFrame.Angles(0, 0, st.roll))
			return true
		end, 3.5)
		local P, d
		S.seq({
			-- la pozza al rallentatore sotto il nemico
			{ 0.3, function()
				if not u.alive then
					return
				end
				local e = S.enemy(u, 40)
				P = S.ground(e and G.pos(e) or S.front(u, 12, ps.aim))
				d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				S.warn(P, 5, 1.6, c)
				S.show("ring", P, { c = c, r = 5, dur = 1.6 })
				S.say(P + UP * 3, "pian... pianino...", c, 1.2)
			end },
			{ 0.85, function()
				if P and u.alive then
					S.hit(u, P, 5, 0, { knock = 0, slow = 1.6, bag = bag })
					S.show("smoke", P + UP, { c = c, n = 5 })
				end
			end },
			-- il lamantino nuota con calma fin li'
			{ 0.4, function()
				if not (P and cow.Parent) then
					return
				end
				st.follow = false
				local from = st.pos
				local to = P - d * 3.5 + UP * 1.5
				st.face = d
				S.anim(1.5, function(a)
					st.pos = from:Lerp(to, S.ease.inOut(a))
					st.roll = math.sin(a * math.pi * 2) * 0.25
				end)
			end },
			-- PANCIATA!
			{ 1.95, function()
				if not (P and cow.Parent and u.alive) then
					return
				end
				local from = st.pos
				S.anim(0.15, function(a)
					st.pos = from + d * 3 * a
					st.roll = math.rad(80) * a
				end)
				S.show("label", P + UP * 5, { tx = "PANCIATA!", c = item.colors[1] or SKIN, size = 1.3 })
				S.show("props", P + UP * 2, { mode = "ball", c = c, n = 8, size = 0.5 })
				S.fx("pulse", { c = c, pos = P, r = 5 })
				S.hit(u, P, 5, 9 * k, { knock = 75, up = 16, fx = item.fx, bag = bag })
			end },
			{ 2.6, function()
				if cow.Parent then
					S.say(cow, "ciao ciao...", c, 0.7)
					local from = st.pos
					S.anim(0.8, function(a)
						st.pos = from + UP * 6 * a
					end)
					S.fade(cow, 0.8)
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			run(ps, item)
		end,
	}
end
