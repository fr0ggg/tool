-- VIOLA DEL PENSIERO (stella S, strike): il pensiero pesantissimo che cade sui nemici resta. In piu' accanto
-- al nemico spunta una viola gigante con la sua faccina pensierosa e una foglia sotto il mento: "HMM... CHE
-- PENSIERINO GLI FACCIO?". Ai suoi piedi atterra un pacchettino piccolo piccolo: "UN PENSIERINO!", tic!
-- La viola ci ripensa: "ANZI... UN PENSIERO!", il pacco si gonfia e salta, TOC! E ci ripensa ancora:
-- "ANZI... UN PENSIERONE!": il pacco diventa enorme, sale in alto e gli ricade addosso, "BADABUM!" (ogni
-- volta il cerchio avvisa, sempre piu' grande). Poi il pacco si apre in coriandoli: "CI HO PENSATO IO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local VIOLET = Color3.fromRGB(110, 60, 170)
	local YELLOW = Color3.fromRGB(255, 210, 60)
	local DARK = Color3.fromRGB(45, 25, 70)
	local LEAF = Color3.fromRGB(80, 150, 70)
	local PAPER = Color3.fromRGB(120, 200, 230)
	local RIBBON = Color3.fromRGB(240, 70, 110)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.4
			rec.expires = G.now() + 4.4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cV = item.colors[1] or VIOLET
				local cY = item.colors[2] or YELLOW
				local c = G.fxColor(item.fx, cV)
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local B = P + side * 5
				local L = 4
				local st = { on = true, s = 1.2, box = B + UP * 3, think = 1 }
				local stem = S.part({ size = Vector3.new(0.35, 3, 0.35), color = LEAF, life = L, pos = B + UP * 1.5 })
				local face = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 3.4, 3.4), color = cV, mat = "Fabric", life = L })
				local mid = S.part({ shape = "Cylinder", size = Vector3.new(0.35, 1.2, 1.2), color = cY, life = L })
				local eyeL = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.8, 0.3), color = DARK, life = L })
				local eyeR = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.8, 0.3), color = DARK, life = L })
				local leaf = S.part({ shape = "Ball", size = Vector3.new(1.4, 0.3, 0.7), color = LEAF, life = L })
				local box = S.part({ size = Vector3.new(1, 1, 1), color = PAPER, life = L })
				local band1 = S.part({ size = Vector3.new(1, 1, 1), color = RIBBON, life = L })
				local band2 = S.part({ size = Vector3.new(1, 1, 1), color = RIBBON, life = L })
				local bow = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = RIBBON, life = L })
				S.loop(function(dt, t)
					if not (st.on and face.Parent) then
						return false
					end
					local H = B + UP * 4.2
					local tilt = math.sin(t * 2.2) * 0.25 * st.think
					local F = CFrame.lookAt(H, H - side) * CFrame.Angles(0, 0, tilt)
					face.CFrame = F * CFrame.Angles(0, math.pi / 2, 0)
					mid.CFrame = F * CFrame.new(0, -0.2, -0.1) * CFrame.Angles(0, math.pi / 2, 0)
					eyeL.CFrame = F * CFrame.new(-0.6, 0.55, -0.2)
					eyeR.CFrame = F * CFrame.new(0.6, 0.55 + 0.15 * st.think, -0.2)
					leaf.CFrame = F * CFrame.new(0.5 + math.sin(t * 6) * 0.15 * st.think, -1.6, -0.4) * CFrame.Angles(0, 0, 0.5)
					local s = st.s
					local bc = CFrame.new(st.box) * CFrame.Angles(0, t * 0.5, 0)
					box.Size = Vector3.new(s, s, s)
					box.CFrame = bc
					band1.Size = Vector3.new(s * 1.04, s * 1.04, s * 0.2)
					band1.CFrame = bc
					band2.Size = Vector3.new(s * 0.2, s * 1.04, s * 1.04)
					band2.CFrame = bc
					bow.Size = Vector3.new(s * 0.45, s * 0.3, s * 0.45)
					bow.CFrame = bc * CFrame.new(0, s * 0.6, 0)
					return S.alive(rec)
				end, L)
				S.show("bubble", face, { tx = "HMM... CHE PENSIERINO GLI FACCIO?", c = cV })
				S.show("glyphs", B + UP * 6, { tx = "?", c = cY, n = 3, mode = "orbit", r = 1.5 })
				local function toss(t0, size, R, warnT, arc, txt, word, dmg, opts)
					G.after(t0, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local Q = S.ground((e and e.alive and G.pos(e)) or P)
						S.say(face, txt, cV, 0.7)
						S.warn(Q, R, warnT, c)
						local from = st.box
						local s0 = st.s
						S.anim(warnT, function(a)
							st.s = s0 + (size - s0) * S.ease.back(math.min(1, a * 2))
							local h = arc * 4 * a * (1 - a)
							if arc > 8 then
								h = (a < 0.75) and arc * S.ease.out(a / 0.75) or arc * (1 - (a - 0.75) / 0.25)
							end
							st.box = from:Lerp(Q + UP * (size / 2), S.ease.inOut(math.min(1, a * 1.3))) + UP * h
						end, function()
							st.box = Q + UP * (size / 2)
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", Q + UP * (size + 3), { tx = word, c = RIBBON, size = 0.6 + size * 0.15 })
							S.hit(u, Q, R, dmg * k, opts)
							if size > 4 then
								S.shake(Q, 1.4)
								S.fx("thud", { pos = Q, r = R })
							end
						end)
					end, "viola pacco")
				end
				toss(0.55, 1.2, 2, 0.55, 3, "UN PENSIERINO!", "TIC!", 3, { knock = 3, fx = item.fx, bag = rec })
				toss(1.2, 2.6, 2.8, 0.6, 3, "ANZI... UN PENSIERO!", "TOC!", 5, { knock = 8, fx = item.fx, bag = rec })
				toss(1.95, 5, 4, 0.9, 12, "ANZI... UN PENSIERONE!", "BADABUM!", 9, { knock = 16, stun = 0.8, fx = item.fx, bag = rec })
				S.seq({
					{ 3.1, function()
						st.think = 0
						S.show("confetti", st.box, { c = cY, c2 = RIBBON, n = 20 })
						S.say(face, "CI HO PENSATO IO!", cY, 0.8)
						S.fade(box, 0.3)
						S.fade(band1, 0.3)
						S.fade(band2, 0.3)
						S.fade(bow, 0.3)
					end },
					{ 3.6, function()
						st.on = false
						S.fade(stem, 0.3)
						S.fade(face, 0.3)
						S.fade(mid, 0.3)
						S.fade(eyeL, 0.3)
						S.fade(eyeR, 0.3)
						S.fade(leaf, 0.3)
					end },
				})
			end, "viola")
		end,
	}
end
