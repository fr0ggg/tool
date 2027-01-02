-- BATTIFILO (stella Q, strike): ai lati del nemico si piantano due picchetti e il filo blu si tende
-- tra loro, "TENDI...". Il filo si alza in mezzo come la corda di un arco (la riga d'avviso) e "TAC!":
-- schiocca a terra lasciando una riga di gesso blu che stordisce. Poi i picchetti saltano di traverso e
-- fanno una seconda riga incrociata, "TAC!": sull'incrocio c'e' una X... e la X fa "PUFF!" di gesso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLUE = Color3.fromRGB(40, 110, 230)
	local YEL = Color3.fromRGB(250, 205, 40)
	local HALF = 7

	local function seg(p, a, b, w)
		local len = (b - a).Magnitude
		if len < 0.05 then
			return
		end
		p.Size = Vector3.new(w, w, len)
		p.CFrame = CFrame.lookAt((a + b) / 2, b)
	end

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
			local k = S.mul(item)
			local cB = item.colors[1] or BLUE
			local cY = item.colors[2] or YEL
			local c = G.fxColor(item.fx, cB)
			local life = 3.6
			local stakeA = S.part({ size = Vector3.new(0.4, 2.2, 0.4), color = cY, mat = "Wood", life = life })
			local stakeB = S.part({ size = Vector3.new(0.4, 2.2, 0.4), color = cY, mat = "Wood", life = life })
			local reel = S.part({ shape = "Cylinder", size = Vector3.new(0.9, 1.6, 1.6), color = cB, life = life })
			local s1 = S.part({ size = Vector3.new(0.12, 0.12, 1), color = cB, neon = true, transp = 1, life = life })
			local s2 = S.part({ size = Vector3.new(0.12, 0.12, 1), color = cB, neon = true, transp = 1, life = life })
			-- A/B = picchetti, pull = quanto e' tirato su il filo in mezzo, len = quanto filo e' steso
			local st = { A = nil, B = nil, pull = 0, len = 0 }
			S.loop(function()
				if not stakeA.Parent then
					return false
				end
				if not st.A then
					return true
				end
				stakeA.CFrame = CFrame.new(st.A + UP * 1.1)
				stakeB.CFrame = CFrame.new(st.B + UP * 1.1)
				reel.CFrame = CFrame.new(st.A + UP * 2.4) * CFrame.Angles(0, 0, math.pi / 2)
				local a = st.A + UP * 0.4
				local b = a:Lerp(st.B + UP * 0.4, st.len)
				local mid = (a + b) / 2 + UP * st.pull
				seg(s1, a, mid, 0.14)
				seg(s2, mid, b, 0.14)
				return true
			end, life)
			local function snapAt(P, axis, at, dmg, word)
				local A, B = P - axis * HALF, P + axis * HALF
				S.seq({
					{ at, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.A, st.B, st.pull, st.len = A, B, 0, 0
						S.fx("thud", { pos = A, r = 1 })
						S.fx("thud", { pos = B, r = 1 })
						S.say(A + UP * 4, "TENDI...", cY, 0.5)
						S.anim(0.25, function(x)
							st.len = x
							if x > 0.1 then
								s1.Transparency, s2.Transparency = 0, 0
							end
						end)
						for i = -1, 1 do
							S.warn(P + axis * (i * 4.5), 2.6, 0.75, c)
						end
					end },
					{ at + 0.3, function()
						S.anim(0.4, function(x)
							st.pull = 5 * S.ease.out(x)
						end)
					end },
					{ at + 0.75, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.pull = 0
						S.show("label", P + UP * 5, { tx = word, c = cB, size = 1.2 })
						S.show("smoke", P + UP * 0.5, { c = cB, n = 6 })
						local chalk = S.part({ size = Vector3.new(0.5, 0.06, HALF * 2), color = cB, cf = CFrame.lookAt(P + UP * 0.05, P + UP * 0.05 + axis), life = 2.6 })
						S.remove(chalk, 2.4)
						S.line(u, A, B, 2.4, dmg * k, { knock = 6, stun = 0.9, fx = item.fx, bag = rec })
					end },
				})
			end
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				S.say(u.model, "UNA RIGA DRITTA!", cY, 0.6)
				snapAt(P, side, 0, 7, "TAC!")
				snapAt(P, d, 1.05, 5, "TAC!")
				S.seq({
					{ 1.8, function()
						if S.alive(rec) and u.alive then
							S.show("label", P + UP * 7, { tx = "X!", c = cY, size = 1.4 })
							S.warn(P, 4, 0.6, c)
						end
					end },
					{ 2.4, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "PUFF!", c = cB, size = 1.3 })
						S.fx("poof", { c = cB, pos = P + UP * 1, r = 4 })
						S.show("smoke", P + UP * 1.5, { c = cB, n = 10 })
						S.hit(u, P, 4, 6 * k, { knock = 14, up = 14, fx = item.fx, bag = rec })
					end },
					{ 2.8, function()
						S.say(st.A and (st.A + UP * 3) or P, "ZZZIP!", cY, 0.5)
						S.anim(0.3, function(x)
							st.len = 1 - x
						end, function()
							s1.Transparency, s2.Transparency = 1, 1
							S.fade(stakeA, 0.3)
							S.fade(stakeB, 0.3)
							S.fade(reel, 0.3)
						end)
					end },
				})
			end, "battifilo")
		end,
	}
end
