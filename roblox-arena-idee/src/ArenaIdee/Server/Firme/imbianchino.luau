-- IMBIANCHINO (stella R, trap): la vernice fresca che incolla resta. In piu' l'imbianchino fa le cose per
-- bene: attorno al nemico un rotolo di NASTRO DI CARTA corre da solo e disegna un quadrato perfetto, un lato
-- alla volta (il riquadro e' l'avviso). "BORDI DRITTI!": dentro il quadrato la vernice si allarga a vista
-- d'occhio, "PRIMA MANO!", e lo appiccica. Poi il momento piu' bello: "E ORA... LO STRAPPO!", il nastro si
-- stacca tutto d'un colpo da un angolo, schiocca come una frusta di carta e lo ribalta. "CHE PULIZIA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local TAPE = Color3.fromRGB(235, 215, 150)
	local PAINT = Color3.fromRGB(150, 205, 240)
	local W = 4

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
				local cP = item.colors[2] or PAINT
				local c = G.fxColor(item.fx, cP)
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local F = CFrame.fromMatrix(P, Vector3.new(-d.Z, 0, d.X), UP)
				local C = { Vector3.new(W, 0, W), Vector3.new(-W, 0, W), Vector3.new(-W, 0, -W), Vector3.new(W, 0, -W) }
				local L = 4
				local strips, len = {}, {}
				for i = 1, 4 do
					strips[i] = S.part({ size = Vector3.new(0.9, 0.08, 0.1), color = TAPE, mat = "Fabric", life = L })
					len[i] = 0
				end
				local roll = S.part({ shape = "Cylinder", size = Vector3.new(0.9, 1.4, 1.4), color = TAPE, mat = "Fabric", life = 1.4 })
				local paint = S.part({ size = Vector3.new(0.1, 0.06, 0.1), color = cP, transp = 0.1, life = L })
				local st = { paint = 0, peel = 0, roll = 1 }
				S.loop(function(dt, t)
					if not strips[1].Parent then
						return false
					end
					for i = 1, 4 do
						local a = F * C[i]
						local b = F * C[(i % 4) + 1]
						local l = math.max(0.1, len[i] * W * 2)
						local lift = 0
						if st.peel > 0 then
							lift = math.max(0, st.peel * 6 - (i - 1) * 1.5)
						end
						local q = a:Lerp(b, len[i] / 2) + UP * (0.05 + lift)
						strips[i].Size = Vector3.new(0.9, 0.08, l)
						strips[i].CFrame = CFrame.lookAt(q, b + UP * (0.05 + lift * 0.4)) * CFrame.Angles(math.sin(t * 30) * math.min(1, lift) * 0.4, 0, 0)
					end
					local s = math.max(0.1, st.paint * (W * 2 - 0.9))
					paint.Size = Vector3.new(s, 0.06, s)
					paint.CFrame = F * CFrame.new(0, 0.04, 0)
					return true
				end, L)
				S.say(P + UP * 6, "NASTRO DI CARTA!", TAPE, 0.8)
				S.warn(P, W, 1.2, c)
				for i = 1, 4 do
					G.after((i - 1) * 0.22, function()
						local a = F * C[i]
						local b = F * C[(i % 4) + 1]
						S.anim(0.22, function(x)
							len[i] = x
							if roll.Parent then
								roll.CFrame = CFrame.lookAt(a:Lerp(b, x) + UP * 0.7, b + UP * 0.7) * CFrame.Angles(x * 8, 0, 0)
							end
						end)
					end, "imbianchino nastro")
				end
				S.seq({
					{ 0.95, function()
						S.fade(roll, 0.3)
						S.say(P + UP * 6, "BORDI DRITTI!", TAPE, 0.5)
					end },
					{ 1.2, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.say(P + UP * 7, "PRIMA MANO!", cP, 0.6)
						S.anim(0.3, function(a)
							st.paint = S.ease.out(a)
						end, function()
							if S.alive(rec) and u.alive then
								S.show("label", P + UP * 5, { tx = "SPLAF!", c = cP, size = 1.1 })
								S.hit(u, P, W, 6 * k, { knock = 0, slow = 2.5, stun = 0.4, fx = item.fx, bag = rec })
							end
						end)
					end },
					{ 1.9, function()
						S.say(P + UP * 7, "E ORA... LO STRAPPO!", TAPE, 0.7)
						S.warn(P, W, 0.65, c)
					end },
					{ 2.55, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.35, function(a)
							st.peel = a
						end)
						S.show("label", P + UP * 6, { tx = "STRAPP!", c = TAPE, size = 1.3 })
						S.hit(u, P, W, 8 * k, { knock = 10, up = 22, fx = item.fx, bag = rec })
					end },
					{ 3.2, function()
						S.say(P + UP * 5, "CHE PULIZIA!", cP, 0.6)
						for i = 1, 4 do
							S.fade(strips[i], 0.4)
						end
						S.fade(paint, 0.6)
					end },
				})
			end, "imbianchino")
		end,
	}
end
