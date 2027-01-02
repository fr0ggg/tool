-- SCIVOLO D'EMERGENZA (stella P, build): la rampa gialla per saltare sopra i nemici si gonfia come sempre.
-- In piu' a mezz'aria, davanti al nemico, si apre un PORTELLONE bianco: "PFSSSH!", ne esce uno scivolo
-- gonfiabile giallo che si allunga a sbuffi fino ai suoi piedi (il cerchio in fondo e' l'avviso).
-- "SALTARE E SCIVOLARE!": giu' scendono tre giubbotti di salvataggio arancioni, "WHEEE!", che in fondo si
-- gonfiano di colpo addosso a lui, "PUFF!". L'ultimo e' gigante. Poi lo scivolo si sgonfia: "PFFFFF...".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YEL = Color3.fromRGB(255, 205, 40)
	local ORA = Color3.fromRGB(255, 120, 30)
	local WHITE = Color3.fromRGB(240, 242, 248)
	local DARK = Color3.fromRGB(45, 50, 60)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.6
			rec.expires = G.now() + 4.6
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cY = item.colors[1] or YEL
			local cO = item.colors[2] or ORA
			local c = G.fxColor(item.fx, cO)
			local L = 4.2
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (S.ground(G.pos(u)) + dir * 14))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				-- il portellone a mezz'aria, 9 stud prima del nemico
				local D = S.ground(P - d * 9) + UP * 7
				local F = S.face(D, d)
				local hole = S.part({ size = Vector3.new(3.6, 5, 0.4), cf = F, color = DARK, life = L })
				local door = S.lid(hole, { size = Vector3.new(3.8, 5.2, 0.3), pos = Vector3.new(0, 0, -0.3), hinge = Vector3.new(-1.9, 0, 0), axis = "y", color = WHITE })
				S.remove(door.part, L)
				local A = D - UP * 2.2 + d * 0.6
				local B = P - d * 1.2 + UP * 0.4
				local full = (B - A).Magnitude
				local ud = (B - A).Unit
				local bed = S.part({ size = Vector3.new(3.6, 0.6, 0.2), color = cY, mat = "Fabric", life = L })
				local railL = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 1, 1), color = cY, mat = "Fabric", life = L })
				local railR = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 1, 1), color = cY, mat = "Fabric", life = L })
				local st = { len = 0.2, th = 0.6 }
				S.loop(function()
					if not bed.Parent then
						return false
					end
					local l = math.max(0.2, st.len)
					local mid = A + ud * (l / 2)
					local cf = CFrame.lookAt(mid, mid + ud)
					bed.Size = Vector3.new(3.6, st.th, l)
					bed.CFrame = cf
					local r = st.th * 1.7
					railL.Size = Vector3.new(l, r, r)
					railR.Size = Vector3.new(l, r, r)
					railL.CFrame = cf * CFrame.new(-1.9, st.th * 0.6, 0) * CFrame.Angles(0, math.pi / 2, 0)
					railR.CFrame = cf * CFrame.new(1.9, st.th * 0.6, 0) * CFrame.Angles(0, math.pi / 2, 0)
					return S.alive(rec)
				end, L)
				door:open(0.25, -110)
				S.say(D + UP * 3.5, "PFSSSH!", cY, 0.7)
				-- si gonfia a tre sbuffi
				for i = 1, 3 do
					G.after(0.15 + (i - 1) * 0.22, function()
						local from = st.len
						S.anim(0.18, function(a)
							st.len = from + (full / 3) * S.ease.back(a)
						end)
						S.show("smoke", A + ud * (full * i / 3), { c = WHITE, n = 2 })
					end, "scivolo sbuffo")
				end
				S.warn(P, 3.6, 1.8, c)
				S.say(D + UP * 4, "SALTARE E SCIVOLARE!", cO, 1)
				local function vest(at, big)
					G.after(at, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local s = big and 1.8 or 1
						local v = S.part({ size = Vector3.new(1.6, 1.9, 0.7) * s, color = cO, mat = "Fabric", life = 1.4 })
						local strap = S.part({ size = Vector3.new(0.3, 1.95, 0.75) * s, color = WHITE, life = 1.4 })
						S.anim(0.45, function(a)
							local p = A:Lerp(B, a) + UP * (0.9 * s + 0.4)
							local cf = CFrame.lookAt(p, p + ud) * CFrame.Angles(math.rad(-70), 0, 0)
							v.CFrame = cf
							strap.CFrame = cf
						end, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							local p0 = P + UP * 1.5
							S.anim(0.15, function(a)
								v.Size = Vector3.new(1.6, 1.9, 0.7) * s * (1 + a * 1.2)
								v.CFrame = CFrame.new(p0)
								strap.CFrame = CFrame.new(p0)
							end)
							S.fade(v, 0.6)
							S.fade(strap, 0.6)
							S.show("label", P + UP * 6, { tx = big and "SUPER PUFF!" or "PUFF!", c = cO, size = big and 1.3 or 0.8 })
							if big then
								S.shake(P, 0.4)
								S.hit(u, P, 4.2, 9 * k, { knock = 22, up = 12, stun = 0.4, fx = item.fx, bag = rec })
							else
								S.hit(u, P, 3.6, 4 * k, { knock = 6, up = 8, fx = item.fx, bag = rec })
							end
						end)
						S.say(v, "WHEEE!", cO, 0.5)
					end, "scivolo giubbotto")
				end
				vest(0.85, false)
				vest(1.2, false)
				G.after(1.6, function()
					S.warn(P, 4.2, 0.85, c)
					S.say(D + UP * 4, "L'ULTIMO E' GROSSO!", cY, 0.8)
				end, "scivolo avviso")
				vest(2.0, true)
				G.after(2.9, function()
					S.say(A, "PFFFFF...", cY, 0.8)
					local l0 = st.len
					S.anim(0.6, function(a)
						st.len = l0 * (1 - a * 0.8)
						st.th = 0.6 * (1 - a * 0.7)
					end)
					door:close(0.3)
					S.fade(hole, 0.6)
					S.fade(bed, 0.6)
					S.fade(railL, 0.6)
					S.fade(railR, 0.6)
				end, "scivolo sgonfio")
			end, "scivolo_emergenza")
		end,
	}
end
