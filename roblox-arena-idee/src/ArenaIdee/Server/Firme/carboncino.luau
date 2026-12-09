-- CARBONCINO (stella K, melee): i due tratti neri che sporcano restano. Al primo colpo e poi ogni quattro
-- scende dal cielo un POLLICE gigante, come quello di chi sfuma il disegno: "SFUMIAMO UN PO'...". Per
-- terra si accende la corsia, il pollice si appoggia e la percorre tutta strofinando, "FRUSH!": chi c'e'
-- sopra viene trascinato via, tutto grigio e rallentato, e dietro resta una striscia sfumata di carbone.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SKIN = Color3.fromRGB(240, 195, 160)
	local NAIL = Color3.fromRGB(255, 225, 220)
	local SOOT = Color3.fromRGB(45, 45, 50)

	local function smudge(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		w.smudgeBusy = G.now() + 3
		local k = S.mul(item)
		local cS = item.colors[1] or SOOT
		local cG = item.colors[2] or Color3.fromRGB(90, 90, 95)
		local c = G.fxColor(item.fx, cG)
		G.after(0.15, function()
			if not u.alive then
				return
			end
			local e = S.enemy(u, 45)
			local P = S.ground(e and G.pos(e) or (G.pos(u) + S.dir(u, ps.aim) * 12))
			local d = G.flatDir(G.pos(u), P)
			if d.Magnitude < 0.1 then
				d = S.dir(u, ps.aim)
			end
			local A = P - d * 4
			local B = P + d * 6
			local L = 2.4
			local lane = S.part({ size = Vector3.new(4.5, 0.06, 10), color = c, neon = true, transp = 0.6, life = 0.75, cf = S.face((A + B) / 2 + UP * 0.08, d) })
			local finger = S.part({ shape = "Cylinder", size = Vector3.new(6, 3, 3), color = SKIN, life = L })
			local tip = S.part({ shape = "Ball", size = Vector3.new(3, 3, 3), color = SKIN, life = L })
			local nail = S.part({ size = Vector3.new(1.8, 0.3, 1.6), color = NAIL, life = L })
			local smear = S.part({ size = Vector3.new(3.6, 0.08, 0.2), color = cS, transp = 0.35, life = L + 0.6 })
			local st = { pos = A + UP * 10, len = 0 }
			S.loop(function(dt, t)
				if not finger.Parent then
					return false
				end
				-- il pollice e' inclinato all'indietro, polpastrello in basso
				local base = S.face(st.pos, d) * CFrame.Angles(0.9, 0, 0)
				tip.CFrame = CFrame.new(st.pos + UP * 1.5)
				finger.CFrame = base * CFrame.new(0, 1.5, 3) * CFrame.Angles(0, math.pi / 2, 0)
				nail.CFrame = base * CFrame.new(0, 2.9, 1.2)
				if st.len > 0.1 then
					smear.Size = Vector3.new(3.6, 0.08, st.len)
					smear.CFrame = S.face(A + d * (st.len / 2) + UP * 0.06, d)
				end
				return t < L
			end, L)
			S.say(u.model, "SFUMIAMO UN PO'...", cG, 0.9)
			S.warn(P, 3, 0.7, c)
			S.anim(0.5, function(a)
				st.pos = A + UP * (10 - 10 * S.ease.out(a))
			end)
			local seen = {}
			S.seq({
				{ 0.7, function()
					if not u.alive then
						return
					end
					S.show("label", A + UP * 6, { tx = "FRUSH!", c = cG, size = 1.1 })
					local last = A
					S.anim(0.55, function(a)
						st.pos = A:Lerp(B, a) + UP * math.abs(math.sin(a * 18)) * 0.25
						st.len = (B - A).Magnitude * a
						if not u.alive then
							return
						end
						local now = A:Lerp(B, a)
						S.sweep(u, last, now, 2.6, 8 * k, { knock = 20, slow = 1.5, fx = item.fx, bag = w }, seen)
						last = now
					end, function()
						S.show("smoke", B + UP, { c = cS, n = 6 })
					end)
				end },
				{ 1.35, function()
					S.say(B + UP * 5, "SFUMATO!", cS, 0.7)
					S.show("ring", B + UP * 0.3, { c = cS, r = 3, n = 3 })
					S.anim(0.4, function(a)
						st.pos = B + UP * 10 * a * a
					end)
				end },
				{ 1.8, function()
					S.fade(finger, 0.4)
					S.fade(tip, 0.4)
					S.fade(nail, 0.4)
					S.fade(smear, 1)
					if lane.Parent then
						S.fade(lane, 0.1)
					end
				end },
			})
		end, "carboncino")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.smudgeBusy or 0) then
				return
			end
			smudge(ps, item, w)
		end,
	}
end
