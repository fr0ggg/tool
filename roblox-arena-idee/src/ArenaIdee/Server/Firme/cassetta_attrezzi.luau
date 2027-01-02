-- CASSETTA DEGLI ATTREZZI (stella L, build): la torretta fai-da-te resta. In piu' accanto a te una
-- cassetta rossa apre il coperchio e tira fuori il METRO A NASTRO: "MISURIAMO...". Il nastro giallo corre
-- per terra fino al nemico e il gancetto lo aggancia ("12 METRI!"). Poi "ZZZIP!": il nastro si riavvolge
-- ma il gancio tiene, cosi' e' la cassetta a volargli addosso, e gli morde le gambe col coperchio: "CLAC!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(210, 45, 40)
	local STEEL = Color3.fromRGB(175, 180, 190)
	local TAPE = Color3.fromRGB(255, 215, 40)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4
			rec.expires = G.now() + 4
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cR = item.colors[1] or RED
			local cS = item.colors[2] or STEEL
			local c = G.fxColor(item.fx, TAPE)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				local P = S.ground(e and G.pos(e) or spot)
				local d0 = G.flatDir(G.pos(u), P)
				if d0.Magnitude < 0.1 then
					d0 = dir
				end
				local B = S.ground(G.pos(u) + d0 * 3 + Vector3.new(-d0.Z, 0, d0.X) * 2.5)
				local d = G.flatDir(B, P)
				if d.Magnitude < 0.1 then
					d = d0
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local rot = CFrame.fromMatrix(Vector3.new(), side, UP)
				local body = S.part({ size = Vector3.new(3.2, 1.8, 1.8), color = cR, life = 3.6 })
				local lid = S.part({ size = Vector3.new(3.2, 0.3, 1.8), color = cR, life = 3.6 })
				local handle = S.part({ size = Vector3.new(1.6, 0.25, 0.25), color = cS, mat = "Metal", life = 3.6 })
				local case = S.part({ shape = "Cylinder", size = Vector3.new(0.9, 1.5, 1.5), color = TAPE, life = 3.6 })
				local tape = S.part({ size = Vector3.new(0.7, 0.08, 0.1), color = TAPE, mat = "Metal", life = 3.6 })
				local hook = S.part({ size = Vector3.new(0.9, 0.7, 0.2), color = cS, mat = "Metal", life = 3.6 })
				local st = { box = B, open = 0, len = 0, up = 0 }
				S.loop(function(dt, t)
					if not body.Parent then
						return false
					end
					local cf = CFrame.new(st.box + UP * 0.9) * rot
					body.CFrame = cf
					local hinge = cf * CFrame.new(0, 0.95, 0.9)
					lid.CFrame = hinge * CFrame.Angles(math.rad(100) * st.open, 0, 0) * CFrame.new(0, 0, -0.9)
					handle.CFrame = lid.CFrame * CFrame.new(0, 0.25, 0)
					local cp = st.box + UP * (1.9 + st.up * 1.2) + d * 0.6
					case.CFrame = CFrame.new(cp) * rot
					local tip = S.ground(cp + d * st.len) + UP * 0.35
					if st.len < 0.2 then
						tip = cp + d * 0.8
					end
					local l = math.max(0.1, (tip - cp).Magnitude)
					tape.Size = Vector3.new(0.7, 0.08, l)
					tape.CFrame = CFrame.lookAt((cp + tip) / 2, tip)
					hook.CFrame = CFrame.lookAt(tip + d * 0.2, tip + d * 2)
					return S.alive(rec)
				end, 3.6)
				S.anim(0.3, function(a)
					st.open = S.ease.back(a)
					st.up = a
				end)
				S.say(B + UP * 4, "MISURIAMO...", c, 0.8)
				local dist = (P - B).Magnitude
				S.warn(P, 3, 0.9, c)
				S.seq({
					{ 0.35, function()
						S.anim(0.55, function(a)
							st.len = (dist + 0.5) * S.ease.out(a)
						end)
					end },
					{ 0.9, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 5, { tx = tostring(math.floor(dist + 0.5)) .. " METRI!", c = c, size = 1 })
						S.hit(u, P, 3, 3 * k, { knock = 0, stun = 0.9, fx = item.fx, bag = rec })
						S.warn(P, 3.5, 0.95, c)
					end },
					{ 1.2, function()
						if not S.alive(rec) then
							return
						end
						S.say(B + UP * 4, "ZZZIP!", c, 0.6)
						local from = st.box
						local to = S.ground(P - d * 2)
						local L0 = st.len
						S.anim(0.45, function(a)
							st.box = from:Lerp(to, a) + UP * (3 * 4 * a * (1 - a))
							st.len = math.max(0, L0 - (to - from).Magnitude * a)
						end)
					end },
					{ 1.65, function()
						S.anim(0.15, function(a)
							st.open = 1 + a * 0.3
						end)
					end },
					{ 1.85, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.1, function(a)
							st.open = 1.3 * (1 - a)
						end)
						S.show("label", P + UP * 6, { tx = "CLAC!", c = cR, size = 1.4 })
						S.show("props", P + UP * 2, { mode = "ball", c = cS, c2 = c, n = 8, size = 0.4 })
						S.fx("thud", { pos = P, r = 3.5 })
						S.hit(u, P, 3.5, 7 * k, { knock = 20, up = 14, stun = 0.4, fx = item.fx, bag = rec })
					end },
					{ 2.5, function()
						S.fade(body, 0.4)
						S.fade(lid, 0.4)
						S.fade(handle, 0.4)
						S.fade(case, 0.4)
						S.fade(tape, 0.4)
						S.fade(hook, 0.4)
					end },
				})
			end, "cassetta attrezzi")
		end,
	}
end
