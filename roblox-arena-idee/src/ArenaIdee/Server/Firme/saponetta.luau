-- SAPONETTA (stella G, trappola): la saponetta diventa una pietra da curling! Prima a terra si accende la
-- sua pista fino al nemico (i cerchi = l'avviso), poi parte scivolando mentre una spazzolina le corre
-- davanti strofinando come una matta ("SCRUB SCRUB!"). Chi viene preso pattina via girando come una
-- trottola ("WOOOH!"). Dietro resta una scia di schiuma che dopo un attimo scoppia: "POP POP POP!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(250, 170, 200)
	local FOAM = Color3.fromRGB(245, 250, 255)
	local BRUSH = Color3.fromRGB(240, 200, 60)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.5
			rec.expires = G.now() + 4.5
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local c = item.colors[1] or PINK
			local fc = G.fxColor(item.fx, FOAM)
			local s = math.clamp(item.size or 1, 0.8, 1.6)
			S.say(u.model, "TUTTI IN PISTA!", c, 0.7)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 45)
				local at = S.ground(e and G.pos(e) or S.aim(u, rec.ps.aim, 30))
				local from = S.ground(G.pos(u))
				local fwd = G.flatDir(from, at)
				if fwd.Magnitude < 0.5 then
					fwd = S.dir(u, rec.ps.aim)
				end
				from = S.ground(from + fwd * 2.5)
				local to = S.ground(at + fwd * 5)
				local len = (to - from).Magnitude
				local n = math.clamp(math.floor(len / 4.5), 2, 8)
				for i = 1, n do
					S.warn(S.ground(from:Lerp(to, i / n)), 2.4, 0.75, c)
				end
				S.show("label", at + UP * 5, { tx = "OCCHIO, SCIVOLA!", c = c, size = 0.8 })
				local soap = S.part({ size = Vector3.new(2.2, 0.9, 1.5) * s, color = c, mat = "Glass", life = 2.6 })
				local stick = S.part({ size = Vector3.new(0.25, 0.25, 2.4), color = BRUSH, life = 2 })
				local hair = S.part({ size = Vector3.new(1.6, 0.4, 0.5), color = Color3.fromRGB(120, 80, 40), life = 2 })
				local pos = from
				local sliding = false
				S.loop(function(dt, t)
					if not soap.Parent then
						return false
					end
					local cf = S.face(pos + UP * 0.45 * s, fwd)
					soap.CFrame = cf * CFrame.Angles(0, sliding and t * 9 or 0, 0)
					if stick.Parent then
						local wig = math.sin(t * 30) * 0.9
						local b = cf * CFrame.new(wig, -0.2, -2.6 * s)
						hair.CFrame = b
						stick.CFrame = b * CFrame.new(0, 0.9, 0.9) * CFrame.Angles(math.rad(40), 0, 0)
					end
					return t < 2.6
				end, 2.8)
				S.say(stick, "SCRUB SCRUB!", BRUSH, 0.8)
				local seen, foam = {}, {}
				S.seq({
					{ 0.75, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						sliding = true
						local last = pos
						S.anim(0.6, function(a)
							pos = S.ground(from:Lerp(to, S.ease.out(a)))
							local hits = S.sweep(u, last, pos, 1.6 * s, 10 * k, { knock = 35, slow = 1.5, fx = item.fx, bag = rec }, seen)
							for i = 1, #hits do
								S.status(hits[i], "confuse", 1.5, 1, u)
								S.show("label", G.pos(hits[i]) + UP * 5, { tx = "WOOOH!", c = fc })
							end
							if (pos - last).Magnitude > 0.01 and #foam < 7 and (#foam == 0 or (pos - foam[#foam].Position).Magnitude > 3) then
								foam[#foam + 1] = S.part({ shape = "Ball", size = Vector3.new(2.4, 0.9, 2.4), color = fc, transp = 0.25, life = 2.4, cf = CFrame.new(pos + UP * 0.3) })
							end
							last = pos
						end, function()
							S.remove(stick)
							S.remove(hair)
							S.fx("poof", { c = fc, pos = pos, r = 3 })
						end)
					end },
					{ 1.5, function()
						for i = 1, #foam do
							S.warn(foam[i].Position, 2.2, 0.6, fc)
						end
						S.show("sparkle", pos + UP, { c = fc, n = 10 })
					end },
					{ 2.1, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local done = {}
						for i = 1, #foam do
							local f = foam[i]
							if f.Parent then
								S.fx("pop", { c = fc, pos = f.Position, r = 2.2 })
								local _, list = S.hit(u, f.Position, 2.2, 3 * k, { knock = 8, skip = done, fx = item.fx, bag = rec })
								for j = 1, #list do
									done[list[j].u] = true
								end
								S.remove(f)
							end
						end
						S.show("label", pos + UP * 4, { tx = "POP POP POP!", c = fc, size = 0.8 })
						S.fade(soap, 0.4)
					end },
				})
			end, "saponetta")
		end,
	}
end
