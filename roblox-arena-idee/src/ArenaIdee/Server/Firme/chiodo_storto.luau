-- CHIODO STORTO (stella N, throw): i chiodi storti che curvano, rimbalzano e infettano partono come sempre.
-- In piu' accanto al nemico si pianta un CHIODONE arrugginito e un martello gigante prova a piantarlo:
-- "TOC!"... il chiodo si piega verso il nemico. "TOC!"... si piega ancora, ora gli fa da tettoia sopra la
-- testa. "ORA LO RADDRIZZO!": terza martellata, il martello scivola sulla testa storta e "BONK!" la prende
-- lui (ogni colpo ha il suo cerchio). Il chiodo, offeso, schizza fuori da terra: "BOING!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RUST = Color3.fromRGB(150, 85, 50)
	local IRON = Color3.fromRGB(120, 120, 130)
	local WOOD = Color3.fromRGB(165, 115, 70)

	-- cilindro da a a b (largo w)
	local function rod(p, a, b, w, up)
		local len = (b - a).Magnitude
		if len < 0.05 then
			return
		end
		p.Size = Vector3.new(len, w, w)
		p.CFrame = CFrame.lookAt((a + b) / 2, b, up) * CFrame.Angles(0, math.pi / 2, 0)
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cR = item.colors[1] or RUST
			local cI = item.colors[2] or IRON
			local c = G.fxColor(item.fx, Color3.fromRGB(140, 220, 90))
			local L = 3.9
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local N = P + side * 1.6
				local low = S.part({ shape = "Cylinder", color = cR, mat = "Metal", life = L })
				local high = S.part({ shape = "Cylinder", color = cR, mat = "Metal", life = L })
				local head = S.part({ shape = "Cylinder", size = Vector3.new(0.35, 1.8, 1.8), color = cI, mat = "Metal", life = L })
				local hHead = S.part({ size = Vector3.new(1.8, 1.8, 3.4), color = Color3.fromRGB(90, 90, 100), mat = "Metal", life = L })
				local hStick = S.part({ size = Vector3.new(0.5, 5, 0.5), color = WOOD, mat = "Wood", life = L })
				-- bend = piega della punta di sopra verso il nemico; hp = dove sta il martello
				local st = { y = 12, bend = 0, hp = N + UP * 13, tilt = 0, top = N }
				S.loop(function()
					if not low.Parent then
						return false
					end
					local base = N + UP * (st.y - 0.6)
					local J = base + UP * 3
					rod(low, base, J, 0.6, d)
					local du = UP * math.cos(st.bend) - side * math.sin(st.bend)
					local T = J + du * 3
					rod(high, J, T, 0.6, d)
					head.CFrame = CFrame.lookAt(T, T + du, d) * CFrame.Angles(0, math.pi / 2, 0)
					st.top = T
					local hc = CFrame.lookAt(st.hp, st.hp + side) * CFrame.Angles(st.tilt, 0, 0)
					hHead.CFrame = hc
					hStick.CFrame = hc * CFrame.new(0, 3.3, 0)
					return S.alive(rec)
				end, L)
				S.anim(0.25, function(a)
					st.y = 12 * (1 - a * a)
				end)
				S.say(N + UP * 8, "TIENI FERMO!", cI, 0.6)
				-- una martellata: avviso, il martello cala, la punta si piega
				local function knock(t0, text, bendTo, dmg, opts, r)
					G.after(t0, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.warn(P, r, 0.6, c)
						local h0 = st.hp
						S.anim(0.4, function(a)
							st.hp = h0:Lerp(st.top + UP * 5, S.ease.out(a))
						end)
					end, "chiodo su")
					G.after(t0 + 0.6, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local h0 = st.hp
						local target = (bendTo == nil) and (P + UP * 1.2) or (st.top + UP * 1)
						local b0 = st.bend
						S.anim(0.1, function(a)
							st.hp = h0:Lerp(target, a)
							if bendTo then
								st.bend = b0 + (bendTo - b0) * a
							else
								st.tilt = 0.5 * a
							end
						end)
						S.show("label", P + UP * 6, { tx = text, c = cI, size = dmg > 6 and 1.3 or 0.9 })
						opts.fx = item.fx
						opts.bag = rec
						S.hit(u, P, r, dmg * k, opts)
						S.fx("thud", { pos = P, r = r })
					end, "chiodo giu'")
				end
				knock(0.3, "TOC!", 0.8, 3, { knock = 3 }, 3)
				knock(1.0, "TOC!", 1.6, 4, { knock = 3, slow = 1.5 }, 3)
				G.after(1.75, function()
					S.say(N + UP * 9, "ORA LO RADDRIZZO!", cI, 0.6)
				end, "chiodo battuta")
				knock(1.75, "BONK!", nil, 9, { knock = 14, up = 12, stun = 0.7 }, 3.4)
				G.after(2.7, function()
					if not low.Parent then
						return
					end
					S.show("label", N + UP * 5, { tx = "BOING!", c = cR, size = 1 })
					S.anim(0.5, function(a)
						st.y = 10 * a
						st.bend = 1.6 * (1 - a)
						st.hp = st.hp + UP * 0.3
					end)
				end, "chiodo via")
				G.after(3.3, function()
					S.fade(low, 0.3)
					S.fade(high, 0.3)
					S.fade(head, 0.3)
					S.fade(hHead, 0.3)
					S.fade(hStick, 0.3)
				end, "chiodo fine")
			end, "chiodo storto")
		end,
	}
end
